---
name: create-template-project
description: Use when creating a new iOS project from the bundled templateProject asset, including copying the template, renaming templateProject placeholders, and installing ob-swift-figma into the generated project without running any ob-swift-figma task.
---

# CreateTemplateProject

## Overview

Create a new iOS project by copying the bundled `assets/templateProject` directory, adapting its project names, and installing the `ob-swift-figma` skill into the generated project for later use.

Use the bundled template as the source of truth. Do not recreate the Xcode project structure from memory.

## Workflow

1. Confirm the new project name and target parent directory. If either is missing, ask for it before writing files.
2. Copy `assets/templateProject` into the target parent directory under the requested project name.
3. Rename project directories and Xcode containers that contain `templateProject`, including:
   - `templateProject.xcodeproj`
   - any `.xcworkspace` package if one exists
   - the inner `templateProject/` app source folder
   - `templateProject.entitlements`
4. Replace textual `templateProject` placeholders in project files and source files. Include `project.pbxproj`, workspace data, `Podfile`, `.plist`, `.entitlements`, Swift files, Ruby files, and other UTF-8 text files.
5. Preserve binary assets and non-text files unchanged.
6. If the user provides a bundle identifier or organization prefix, update matching bundle identifier values. Otherwise leave identifiers from the template intact and mention that they may need manual adjustment.
7. Run a lightweight verification pass:
   - confirm no paths or filenames still use `templateProject`, except inside the bundled skill asset
   - confirm the generated `.xcodeproj` exists, and confirm any copied workspace still resolves
   - if dependencies are available, run `pod install` only when the user asks or the project requires it
8. Install `chaichai9323/ob-swift-figma` into the generated project's `.codex/skills` directory:
   - create `<generated-project>/.codex/skills` if it does not exist
   - install from `https://github.com/chaichai9323/ob-swift-figma`
   - use the skill name `ob-swift-figma`
   - if it is already installed, leave the existing copy unless the user asks to update it
9. Stop after installation. Do not read `ob-swift-figma/SKILL.md`, do not run its preparation/start workflow, and do not copy any of its bundled assets unless the user explicitly asks for that later.

## Safe Defaults

- Never overwrite an existing target project unless the user explicitly approves it.
- Keep the original bundled `assets/templateProject` unchanged.
- Prefer structured filesystem operations for renames, then text replacement for file contents.
- Skip generated folders such as `Pods/`, `DerivedData/`, `build/`, `.git/`, and `.swiftpm/` if they appear in a copied or user-modified target.
- Do not invent signing teams, provisioning profiles, Firebase settings, or App Store credentials.
- Treat `ob-swift-figma` as installed-only setup. If installation fails, report the blocker and the exact generated project path.

## Output

Report the generated project path, renamed Xcode project or workspace path, `ob-swift-figma` installation path, remaining template placeholders if any, and any follow-up setup the user must perform.

## Bundled Resources

- `assets/templateProject/`: the iOS template project copied into each new project.
