package test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
)

func copyFiles(t *testing.T, dir string, files ...string) {
	t.Helper()
	if err := os.MkdirAll(dir, 0700); err != nil {
		t.Fatal(err)
	}
	for _, file := range files {
		data, err := os.ReadFile(file)
		if err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(filepath.Join(dir, filepath.Base(file)), data, 0600); err != nil {
			t.Fatal(err)
		}
	}
}

func TestVirtualNetworkInputs(t *testing.T) {
	dir := t.TempDir()
	copyFiles(t, dir, "../variables.tf", "../locals.tf", "../tests/offline/inputs.tftest.hcl")
	terraform.RunTerraformCommand(t, &terraform.Options{TerraformDir: dir}, "test", "-no-color")
}

// Copy HCL only. Symlinks keep the sibling sources resolvable without copying state.
func TestVirtualNetworkMockedPlanAndExamples(t *testing.T) {
	if os.Getenv("TERRATEST_OFFLINE") == "true" {
		t.Skip("provider tests disabled")
	}
	root := t.TempDir()
	dir := filepath.Join(root, "under-test")
	files, err := filepath.Glob("../*.tf")
	if err != nil {
		t.Fatal(err)
	}
	copyFiles(t, dir, append(files, "../tests/plan.tftest.hcl")...)
	siblings, err := filepath.Glob("../../terraform-azurerm-*")
	if err != nil {
		t.Fatal(err)
	}
	for _, src := range siblings {
		abs, err := filepath.Abs(src)
		if err != nil {
			t.Fatal(err)
		}
		if err := os.Symlink(abs, filepath.Join(root, filepath.Base(src))); err != nil {
			t.Fatal(err)
		}
	}
	check := func(path string) *terraform.Options {
		opts := &terraform.Options{TerraformDir: path}
		terraform.RunTerraformCommand(t, opts, "init", "-backend=false", "-input=false", "-no-color")
		terraform.RunTerraformCommand(t, opts, "validate", "-no-color")
		return opts
	}
	terraform.RunTerraformCommand(t, check(dir), "test", "-no-color")
	for _, example := range []string{"basic", "complete"} {
		t.Run(example, func(t *testing.T) {
			files, err := filepath.Glob(filepath.Join("../examples", example, "*.tf"))
			if err != nil {
				t.Fatal(err)
			}
			path := filepath.Join(dir, "examples", example)
			copyFiles(t, path, files...)
			check(path)
		})
	}
}
