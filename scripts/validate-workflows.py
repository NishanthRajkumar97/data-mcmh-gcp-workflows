"""
Validate all workflow YAML files in the workflows/ directory.
Checks:
  - Valid YAML syntax
  - Contains a 'main' top-level key (required by Cloud Workflows)
  - 'main' contains 'steps' key
"""

import sys
import os
import yaml

WORKFLOWS_DIR = os.path.join(os.path.dirname(__file__), "..", "workflows")


def validate_workflow(filepath: str) -> list[str]:
    """Validate a single workflow YAML file. Returns list of errors."""
    errors = []
    try:
        with open(filepath, "r", encoding="utf-8") as f:
            content = yaml.safe_load(f)
    except yaml.YAMLError as e:
        return [f"Invalid YAML syntax: {e}"]

    if not isinstance(content, dict):
        return [f"Expected a YAML mapping at top level, got {type(content).__name__}"]

    if "main" not in content:
        errors.append("Missing required top-level key: 'main'")
    elif not isinstance(content["main"], dict):
        errors.append("'main' should be a mapping")
    elif "steps" not in content["main"]:
        errors.append("Missing 'steps' key under 'main'")

    return errors


def main():
    if not os.path.isdir(WORKFLOWS_DIR):
        print(f"ERROR: Workflows directory not found: {WORKFLOWS_DIR}")
        sys.exit(1)

    total = 0
    failed = 0

    for workflow_dir in sorted(os.listdir(WORKFLOWS_DIR)):
        workflow_file = os.path.join(WORKFLOWS_DIR, workflow_dir, "workflow.yaml")
        if not os.path.isfile(workflow_file):
            continue

        total += 1
        rel_path = os.path.relpath(workflow_file)
        errors = validate_workflow(workflow_file)

        if errors:
            failed += 1
            print(f"FAIL  {rel_path}")
            for err in errors:
                print(f"      - {err}")
        else:
            print(f"OK    {rel_path}")

    print(f"\n{'='*50}")
    print(f"Validated {total} workflow(s): {total - failed} passed, {failed} failed")

    if failed > 0:
        sys.exit(1)

    if total == 0:
        print("WARNING: No workflow files found")
        sys.exit(1)

    print("All validations passed.")


if __name__ == "__main__":
    main()

