# Agent Skill Installer Specification

`instskill.bat` and `instskill.sh` install a skill directory from the toolkit's `agentskills` folder into a project. The batch script is for Windows; the shell script requires Bash.

## Invocation

```text
instskill.bat <skill_name> <install_path> [--backup]
./instskill.sh <skill_name> <install_path> [--backup]
```

- `skill_name` is the name of a directory beside the installer script.
- `install_path` is an existing project directory.
- `--backup` is optional. Without it, replacement is the default.
- The scripts reject unsupported options and extra arguments.

The option is case-insensitive in the batch script and case-sensitive in the Bash script. Use the lowercase spelling shown above for portable invocations.

## Destination selection

The installer looks for these directories directly under `install_path`, in order:

1. `.agents`
2. `.github`
3. `.claude`

The first directory found determines where the new skill is installed, under its `skills/<skill_name>` subdirectory. If none is found, installation fails. The Bash script creates the selected `skills` directory if needed; the batch script relies on `xcopy` to create the destination path.

Before copying, both scripts check for an existing skill of the same name under the `skills` subdirectory of **each** of the three roots, not only the selected install root. Roots that do not contain the skill are left alone.

## Replacing an existing skill

For each matching existing skill directory:

- **Default (no `--backup`):** remove the existing skill directory. Do not create a backup. Any prior `.bak` directory is left untouched.
- **With `--backup`:** remove any prior `<skill_name>.bak` directory, then rename the existing skill directory to `<skill_name>.bak`.

If backup mode is enabled but no matching skill directory exists at a root, its prior `.bak` is left untouched.

After preparing existing installations, the scripts copy the source skill directory into the selected destination. A successful copy reports that the skill was installed; a failed preparation or copy reports an error and exits unsuccessfully.

## Source and platform-specific behavior

The source directory is expected at `<installer_directory>/<skill_name>`.

- The Bash script verifies that this source directory exists before preparing existing installations. It creates the selected `skills` directory before that check.
- The batch script does not pre-check the source directory; `xcopy` reports a missing source as a copy failure. Preparation of existing installations occurs before the copy attempt.
- The Bash script returns a nonzero status when preparation or copying fails. The batch script checks backup/rename and removal outcomes, then returns the `xcopy` status.

Both scripts require a valid skill name, an existing install path, and at least one recognized agent directory. Failed validation or installation exits unsuccessfully.
