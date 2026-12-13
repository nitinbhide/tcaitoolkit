---
name: repo-nav
description: Generate hierarchical Markdown index files (docmap.md) for a project repository folder structure using progressive disclosure. Also called as Repository Navigation Index generation or docmap generation. Use when users need to create a navigable index of a project's structure for AI coding agents.
metadata: 
    author: Nitin Bhide (nitinbhide@thinkingcraftsman.in)
    version : "1.2.0"
license: Apache 2.0
user-invocable: true
tags:
  - indexing
  - repository-structure
  - codebase-analysis
---

# Project Repository Navigation Index Generation Skill

## Purpose
Analyze a software repository and generate a hierarchy of index files that enables AI coding agents to rapidly understand the repository structure, architecture, implementation details, business features, dependencies, and change impact.

This skill **only generates index files** and is **not to be used by coding agents for project decision making**.

Generate Markdown index files (`DOCMAP.md` at root, `docmap.md` in each folder) that summarize the contents of a local repository using progressive disclosure.

**Progressive Disclosure principle:**

1. A coding agent should be able to understand the repository at a high level by reading a small number of files.
2. The agent should be guided toward the most relevant folders and files.
3. Detailed information should only appear at deeper levels of the hierarchy.
4. Each index/docmap should help the agent decide what to read next.
5. Each index should help the agent decide what files are likely to require modification.
6. Each child index must provide greater detail than its parent.
7. Each parent index must summarize child content.

The primary consumers of the generated indexes are AI coding agents.

DO NOT deviate from this SKILL instructions during the execution of the repo-nav workflow.

## Reference Workflow and Tools
- Use PowerShell on Windows and Bash on Unix-like systems. 
- For a user-oriented explanation of project roots, docmaps, checkpoints, and common prompts, see [`references/help.md`](references/help.md).
- If the user asks for help, present the contents of `references/help.md` first. After presenting it, check whether `rg` is available before proceeding with any other repo-nav operation; if it is unavailable, follow the instructions below.
- `rg` (ripgrep) is a hard prerequisite for this skill. Do not begin repository discovery, inventory creation, or docmap generation until `rg` is confirmed available.
- Use the reference files in this section as part of the workflow. 
  - First check whether `rg` is available, then follow [`references/ripgrepsearch.md`](references/ripgrepsearch.md) for repository discovery, retained inventories, content searches, and `rg`-based validation. 
  - When PowerShell is the selected shell, also follow [`references/powershell.md`](references/powershell.md) for path handling and shell-side validation operations. 
  - When Bash is the selected shell on a Unix-like system, also follow [`references/bash.md`](references/bash.md) for path handling and shell-side validation operations.

- The reference workflow is mandatory: 
  - Do not replace its authoritative inventory with an ad hoc recursive scan,  
  - Do not generate Python, Node.js, or other helper scripts for docmap discovery or validation. 
  - Do not construct ad hoc `rg --files` pipelines (e.g. inline PowerShell/Bash one-liners combining `rg --files` with custom globs, `ForEach-Object`/`awk`/`sed` folder-splitting, or manual counting) as a substitute for the `filelist` scripts. Any request for an eligible file count or a folder/file inventory must be satisfied by invoking `filelist.ps1`/`filelist.sh`, not by hand-rolling an equivalent `rg` command.
- If `rg` is not available, stop immediately and instruct the user: install ripgrep from https://github.com/burntsushi/ripgrep, restart the editor, and then retry the repo-nav skill.

### Authoritative Script Failure

The `filelist`, `detectchanges`, `detect_db`, and `dirlist` scripts, including their platform-specific versions, are authoritative for their respective purposes throughout this workflow. Check each invocation for failure before using its output. If any invocation fails for any reason, including a missing dependency, execution error, or timeout:

- Stop the entire repo-nav run immediately, including work delegated to subagents. Do not use partial output or continue generating or updating indexes, maps, or plans.
- Report the failed script and command, the available error message or exit status, and that the run was stopped. Do not report the run as successful.
- Do not repair, modify, or retry the authoritative script, switch to another platform's script, or create or use a substitute, workaround, or alternative command to perform its work. Leave resolution to the user before a new run.

- The `dirlist` scripts are authoritative for generating the folder execution queue. 
  - For single folder, no recursion, On Windows PowerShell: `./scripts/dirlist.ps1 <folder-path> <output-file>`
  - For single folder, no recursion,  On Bash: `./scripts/dirlist.sh <folder-path> <output-file>`
  - Entire hierarchy of given folder,  on Windows PowerShell`./scripts/dirlist.ps1 <folder-path> <output-file> -Recurse`
  - Entire hierarchy of given folder,  on Bash: `./scripts/dirlist.sh <folder-path> <output-file> -Recurse`

- If `dirlist.ps1` or `dirlist.sh` fails while generating the folder execution queue, do not construct or continue the queue using another command, manual scan, or derived inventory.

- Use the inventory scripts (`filelist.ps1` / `filelist.sh`) as the **required** mechanism for producing the eligible-file count and file/folder inventory. Inventory scripts internally use the `rg` command. They generate a Markdown table listing repository files and sizes.
  
  - For single folder, no recursion, On Windows PowerShell: `./scripts/filelist.ps1 <folder-path> <output-file>`
  - For single folder, no recursion,  On Bash: `./scripts/filelist.sh <folder-path> <output-file>`
  - Entire hierarchy of given folder,  on Windows PowerShell`./scripts/filelist.ps1 <folder-path> <output-file> -Recurse`
  - Entire hierarchy of given folder,  on Bash: `./scripts/filelist.sh <folder-path> <output-file> -Recurse`

- Select the run mode as described in [Run Mode Detection](#run-mode-detection). For incremental runs, use the dedicated `detectchanges` scripts to identify changes; for full-baseline runs, use the `filelist` scripts for the authoritative inventory and continue from the checkpointed plan:
  - On Windows PowerShell: `./scripts/detectchanges.ps1 <folder-or-docmap-path>/docmap.md`
  - On Bash: `./scripts/detectchanges.sh <folder-or-docmap-path>/docmap.md`
  - These scripts read the file entries and sizes recorded in a `docmap.md`, resolve each filename relative to the docmap's parent folder, and compare them with the current filesystem state.
  - If a folder under an existing docmap is not covered by it and has no docmap of its own, the folder is reported as an `ADDED` row (name ending in `/`) followed by all its files as `ADDED`.
  - The script output is the authoritative list of files that still need to be processed. Do not build this list with ad-hoc scripts, or the filelist scripts.
  - At the Designated Root Folder (see below) the docmap file name is `DOCMAP.md`; at every other folder it is `docmap.md`.

## Designated Root Folder (DRF)
A **Designated Root Folder (DRF)** is the logical root for one indexing run: it is where that run's root `DOCMAP.md` and Specialized Repository Navigation Maps are written. DRFs are particularly useful in large repositories where major modules or packages need their own detailed navigation hierarchy and cross-cutting maps. A repository may have multiple DRFs, each scoped to a substantial module or project.

- **Default:** If the user does not specify one, the DRF is the physical top-level folder of the repository.
- **Explicit designation:** The user may designate one or more folders (typically module or package roots) as DRFs instead. Prefer DRFs for large, independently navigable areas; avoid splitting small or tightly coupled folders unnecessarily.
- **Repository root index:** When multiple DRFs are used, the physical project root `DOCMAP.md` is the repository-wide overview. It summarizes the repository at a high level and combines or links to each DRF's root `DOCMAP.md` and specialized maps. Build this overview from the DRF indexes; do not duplicate their detailed content or rescan source files. If the project root is itself the sole DRF, its `DOCMAP.md` serves as both the repository overview and DRF root index.
- **DRF memory folder:** Store each DRF's plan and merge-staging state under `<project root>/.agents/memory/<DRF-key>/`, where the project root is the physical top-level folder of the repository. Derive `<DRF-key>` from the DRF path relative to the project root by replacing each `/` or `\` path separator with `_` (for example, `src\com.drf` becomes `src_com.drf`). Use `root` as the key when the DRF is the project root.
- **Multiple DRFs:** Treat each DRF as an independent indexing run, scoped strictly to its own subtree, with its own `<project root>/.agents/memory/<DRF-key>/docmap_plan.md`, root `DOCMAP.md`, and Specialized Repository Navigation Maps. Never read or write into a sibling DRF's subtree while processing another DRF. After all selected DRFs are complete, create or update the repository-root overview `DOCMAP.md` to connect their maps.
- **Confirm before starting:** Always confirm the DRF(s) for the current run with the user before generating the indexing operation plan. If unspecified, state that the physical repository top will be used as the default DRF.
- **Root Protection:** A DRF's own `DOCMAP.md` is never merged into a parent folder's docmap, even below the small-folder merge threshold, and even when the DRF is not the physical repository top.
- **Folders outside any DRF:** The navigation maps generation should be confined to the DRF's subtree. Folders outside every designated DRF's subtree are out of scope for navigation maps generation and their docmaps should not be modified.

## Run Mode Detection

Determine the run mode independently for each confirmed DRF, using only whether that DRF's own root `DOCMAP.md` exists:

- If the current DRF has a root `DOCMAP.md`, use **incremental mode**. Run the `detectchanges` script for each folder in the DRF subtree, using that folder's index (`DOCMAP.md` at the DRF root and `docmap.md` in other folders), and process the reported changes.
- If the current DRF does not have a root `DOCMAP.md`, use **full-baseline mode**. Use the `filelist` scripts to create the authoritative inventory and continue from the plan if resuming an interrupted run. This remains a full baseline even when a `DOCMAP.md` exists at the physical project root outside the current DRF.
- When the physical project root is itself the current DRF, its root `DOCMAP.md` determines that DRF's run mode. A project-root `DOCMAP.md` does not determine the mode for any other DRF.

## Scope and boundaries

This skill applies only to the explicitly invoked repo-nav workflow for generating or updating `DOCMAP.md` and `docmap.md` files. It is not a general project workflow, coding standard, or replacement for project-wide rules in `AGENTS.md`.


## Objectives

The generated indexes/docmap shall help agents:

- Understand repository architecture
- Understand major business capabilities
- Locate implementation areas
- Understand technology stacks
- Understand dependencies
- Locate related tests
- Locate related specifications
- Evaluate change impact
- Determine which files to read
- Determine which files to modify
- Avoid unnecessary repository exploration
- Facilitate cross-navigation between related files and folders
- Understand the database schema.

---
## Inputs
- Root directory path of the local repository.
- Optional: one or more Designated Root Folder (DRF) paths within the repository. Defaults to the repository's top-level folder when not specified.

## Outputs
- Markdown index files written directly into each folder of the repository.
- The root index file must be generated at each Designated Root Folder using the template `rootdocmap_tmpl.md`.
- When multiple DRFs are used, a repository-root `DOCMAP.md` must summarize and link to the DRF root indexes and cross-navigation maps. If the project root is itself the sole DRF, its root index fulfills both roles.
- All folder-level index files must be generated using the template `folderdocmap_tmpl.md`.

## Behavior
The skill establishes one authoritative repository inventory using only the `filelist` scripts (and the change list using only the `detectchanges` scripts), processes eligible folders from deepest to shallowest, and generates index files containing:
- YAML frontmatter metadata
- Folder-level summary (4–5 lines)
- File listings with short summaries
- Semantic tags
- A conditional per-file `Database` entry listing only the names of tables, views, and indexes defined in that file
- TODO / FIXME / NOTE detections
- Child folder references
- Dependency graph generation is reserved for a future requirement and is not calculated or inferred in the current version
- Use the templates defined in this skills `references/` folder only

### Template Usage
- **Load templates just in time:** Treat template paths in this skill and its references as pointers, not instructions to read them at startup. Do not preload, batch-read, or inspect templates while discovering the repository or preparing a future step. Read only the specific template immediately before creating or updating the artifact that requires it; do not read templates for artifacts that will not be created or updated. Apply this rule to each agent and subagent, including when a template is mentioned in another reference or template. Pass the relevant path and this rule to subagents rather than loading or copying template contents into their instructions. Reuse a template already in the current agent's context; reread it only if needed.
- **Root Index File (`DOCMAP.md`)**  
  Must use `./references/rootdocmap_tmpl.md` when generating or updating a root index, after the merge pass.

- **Folder Index Files (`docmap.md`)**  
  Must use `./references/folderdocmap_tmpl.md` when generating or updating a folder index.

- **Indexing Plan File (`docmap_plan.md`)**  
  Must use `./references/docmap_plan_tmpl.md` when creating or updating `<project root>/.agents/memory/<DRF-key>/docmap_plan.md`. Derive the key as described in "DRF memory folder" above.

- **Indexing Plan Log (`docmap_plan_log.md`)**
  Must use `./references/docmap_plan_log_tmpl.md` when the log does not exist and must be created. Append to an existing log without loading the template solely for that append.

- **Agent Guidance (`AGENTS.md`)**
  Must use `./references/agents_tmpl.md` when adding or updating docmap guidance in the project-root `AGENTS.md`.

Fill the templates used with actual repository data.

### Root Index Requirements
The root `DOCMAP.md` at each Designated Root Folder **must include a section** explaining:
- how the index hierarchy is organized  
- how AI coding agents should use the index  

(The actual instruction text is defined inside the template `rootdocmap_tmpl.md`.)
This file is the primary entry point for all AI agents working on that DRF's project.

## File/Folder Inclusion/Exclusion Rules

### Use of inventory scripts (`filelist.ps1` and `filelist.sh`, `detectchanges.ps1` and `detectchanges.sh`)

The inventory scripts are the **only permitted** way to compute a **full file inventory** of a folder. They respect repository ignore rules.

- You **MUST** run `filelist.ps1` (Windows) or `filelist.sh` (Linux/macOS) whenever you need the full list of files in a folder, such as when generating a DOCMAP from scratch (no existing DOCMAP).
- You **MUST NOT** build a full inventory with any other method, such as `ls`, `dir`, `Get-ChildItem`, `find`, `glob`, `git ls-files`, `tree`, or IDE/agent file-listing tools. Do not infer or hand-write file lists from memory.
- Treat the script output as the complete and final inventory. Do not modify it manually; never add files it did not list.
- Follow [Run Mode Detection](#run-mode-detection) to choose between `detectchanges` and `filelist`; do not substitute ad hoc scans for either workflow.

- Use `-Glob "<pattern>"` to restrict inventory output to matching file types, for example `-Glob "*.{ps1,md}"`. 
- By default, each script lists only files directly in the given folder. 
- Add `-Recurse` to scan recursively from the given folder.
- `-Recurse` and `-Glob` can be combined.

### Included File Types
- Source code (any language)
- Design documents
- Architecture documents and Architecture Decision Records (ADR)
- Specification documents
- Test plans and test cases
- Implementation plans
- SQL files
- Protobuf schema files
- Markdown (`.md`), text, Restructured Text (`.rst`)

### Excluded File Types
- Automatically Excluded by the filelist scripts (`filelist.ps1` and `filelist.sh`)
  - Binary files 
  - file names is starting with '.' ()
  - any file mentioned in ".gitignore" and other ignore files
  - AGENTS.md 
  - CLAUDE.md 
  - DOCMAP.md, docmap.md, *_MAP.md (e.g. FEATURE_MAP.md)
  - all hidden files
- Vendor libraries
- Generated code
- Configuration and settings files (java property files, e.g., `.properties`, `.xml`, `.yaml`, `.yml`, `.ini`, `.settings`)
- Use glob patterns with `-Glob "<pattern>"` to include/exclude additional file types while generating the inventory.

### Excluded Folders
- Default Excluded by the filelist scripts (`filelist.ps1` and `filelist.sh`)
  - folder name starting with '.' (".git", ".agents", ".github")
  - all hidden folders
  - any folder mentioned in ".gitignore" , ".hgignore" and other version control "ignore" files

### Ignore precedence:
- Apply hard excludes first (binary, vendor, generated, hidden files/folders)
- Then Apply "Excluded Folders"
- Then apply ".gitignore" , ".hgignore" , and other version control ignore files
- Then apply included file type filtering

## Search Strategy

Before any repository discovery, folder scan, file inventory, or docmap generation, verify that `rg` (ripgrep) is installed and available on `PATH`.

This is a required prerequisite for this skill. If `rg` is not available, stop immediately and do not proceed with repository analysis.

**Ripgrep availability check**

- On Windows PowerShell, run `Get-Command rg -ErrorAction SilentlyContinue`.
- On Unix-like shells, run `command -v rg`.

If the check succeeds, load and follow the detailed ripgrep instructions in `./references/ripgrepsearch.md`. Use the `filelist` scripts as the first and authoritative repository-discovery/inventory step, followed by targeted content searches from that reference.

If the check fails:

1. Tell the user that ripgrep is required for the repo-nav skill.
2. Instruct the user to install ripgrep from https://github.com/burntsushi/ripgrep.
3. Ask the user to restart the editor or terminal session.
4. Instruct the user to try the repo-nav skill again after the restart.
5. Stop execution; do not continue with any docmap generation or fallback scanning.

Keep searches scoped to the smallest relevant folder, honor repository ignore rules as configured by `rg`, and minimize repeated repository scans. Use PowerShell or shell commands for operations that the selected search tool cannot express.

Use only shell scripts (powershell, bash, batch files) for automation and repository navigation tasks. Do not generate any other types of scripts or code for these purposes.

## Summary Generation Rules
- Folder Summary: concise summary in one paragraph about 4–5 sentences
- File Summary: concise summary in one paragraph about 4–5 sentences
- File summaries must be generated from the actual file contents using LLM analysis. Do not generate or use helper scripts, lookup tables, hard-coded text, fixed templates, or extension-based rules to produce summaries for `.py`, `.md`, `.java`, test, config, script, or other file types. Do not use fixed templates.
- Before summarizing a file, read enough of that file to identify evidence for **its purpose, responsibilities, key concepts, and relationships, implicit and explicit assumptions, known limitations and bugs**. Generate the summary based on identified evidence. If the file content does not provide enough evidence, say so with `confidence: low` instead of inventing a summary. 
- Inspect file contents for database-related function definitions or calls, SQL statements, and ORM queries or model declarations. Use these as evidence to determine whether the file itself defines any database tables, views, or indexes; do not treat queries, references, or use of existing objects as definitions. If it defines one or more tables, views, or indexes, list only their names in that file's `Database` entry. Omit the `Database` entry if the file defines none. Do not include table schemas, view definitions, SQL text, or query details in the entry.
- Detect TODO / FIXME / NOTE. Detect TODO, FIXME, and NOTE case-insensitively in comments and documentation text. Record each occurrence with its line number and exact marker.
- Generate lowercase, deduplicated, alphabetically sorted tags describing the file’s technologies, role, and major concepts.
- Child folders must be ordered lexicographically by relative path
- Every listed child-folder entry must link to a surviving standalone `docmap.md` using a relative path from the current index. Use the form ``- `child/docmap.md` — <summary>``. A folder absorbed by its parent must not be listed as a child link; its summary, file entries, tags, and TODO/FIXME/NOTE entries must be represented inline in the parent index instead.
- Files must be ordered lexicographically by filename within each folder
- TODO / FIXME / NOTE entries for each file must be sorted by line number

- All summaries shall:
  - Be concise
  - Be factual and evidence-based
  - Be generated from the actual file contents
  - Avoid speculation
  - Avoid marketing language
  - Describe intent before implementation

**General File and Folder Summary Rules**
- Write one concise paragraph of about 4–5 sentences, 
- No unsupported claims and implementation trivia
- Report `confidence: low` if the file does not provide enough evidence for a reliable summary. 
- Select only the questions that materially clarify this file; do not force every detail into the summary.

### File Summary

#### Documentation (e.g. *.md, *.rst) File Summary Considerations
The file summary must consider 
- what is documented in this file (e.g. test case, usecase, specification, architecture, design, tech stack etc)
- purpose of the file 
- what are the key concepts in this file ?
- What are the responsibilities, types of files, semantic themes

#### Source code File Summary Considerations
Typical file extensions for source code include e.g. *.cpp, *.java, *.py, *.js, *.ts, *.go, *.rb, *.php, *.cs, *.swift, *.kt, *.m, *.scala, *.rs, *.sh, *.bat, *.ps1, *.pl, *.lua, *.r, *.dart, *.hs, *.erl, *.ex, *.exs, *.clj, *.cljs, *.groovy, *.vb, *.fs, *.fsx, *.jl, *.sql. This is not an exhaustive or authoritative list.
For source code, build a concise account of the file's behavior and role from its definitions and executable logic. Use the following questions to identify the most useful evidence:

- **Purpose and responsibility:** What feature or behavior does this file implement, and what responsibility does it own? Describe intent before implementation details.
- **Important definitions:** Which classes, functions, types, or constants are central to that responsibility? Explain what the important definitions do and how they collaborate; do not produce an inventory of every symbol.
- **Behavior and flow:** What are the important inputs, outputs, state changes, side effects, or error paths? Summarize the main control or data flow when it helps explain the behavior.
- **Algorithms and design:** Mention a significant algorithm, data structure, or design pattern only when it is clearly evidenced by the code and helps explain how the file works. Do not infer a named pattern from superficial resemblance.
- **Relationships:** Describe important interactions with other files or components when supported by imports, calls, types, or other direct evidence. Distinguish what this file defines from functionality it calls or consumes.
- **Assumptions and limitations:** Include assumptions or limitations only when they are explicitly documented or directly observable in this file. Do not perform a separate bug analysis or present an inference as a known bug.

**Good Example of Source Code File Summary**
Implements configuration loading for the application by reading a file, validating required values, and returning a settings object to callers. The `ConfigLoader` coordinates parsing and validation, while `Settings` holds the resulting values. Invalid or missing required values are reported through the loader's error path rather than returned as usable settings. The file delegates file access to the filesystem API and does not define persistence or application startup behavior.

**Bad Example of Source Code File Summary**
Defines `ConfigLoader`, `Settings`, `ConfigError`, `parse_config`, and `validate_settings`. Uses a factory pattern and has bugs when settings are missing.

#### File Summary Considerations for file types other than source code and documentation
- Consider the file's role, content structure, and interactions with other files. 
- Focus on the purpose, key definitions or elements, behavior, and relationships relevant to that file type. 
- Avoid summarizing trivial details or making unsupported claims.

### Folder Summary Considerations
The folder summary must consider
- Summaries of files in the folder
- Folder summaries of child folders

### Small-Folder Docmap Merge
- Every folder's `docmap.md` must first be generated and written to disk in its actual source folder, exactly where that folder lives in the repository. Never withhold a write, or write a folder's docmap to a temporary, staged, cached, or any other non-source location in anticipation of a merge — the merge decision below is a separate, later pass, not a reason to skip or redirect the initial write.
- Merging is a distinct post-processing pass performed only after every folder in the current DRF's subtree already has its own `docmap.md` written to its real source folder. Do not evaluate or apply the merge decision while a folder's docmap is first being generated.
- During the post-processing merge pass, count each folder's immediate file entries plus immediate child-folder entries represented in that written docmap.
- If the total count is less than 10, merge that folder's docmap content into its parent folder's `docmap.md` rather than keeping a separate child index.
- Perform merges from the deepest folders upward so that a parent receives the final content of all eligible descendants.
- Preserve the merged folder's summary, file summaries, child-folder summaries, tags, and TODO/FIXME/NOTE entries in the parent index.
- Rewrite every merged file and folder link relative to the parent docmap's location. Do not leave links relative to the absorbed child folder, and preserve anchors or other link fragments when present.
- Do not retain a child-folder link for an absorbed folder. Child-folder links in the parent may reference only standalone child indexes that survive the merge.
- Update the parent folder summary and entry counts after each merge, then remove the absorbed child `docmap.md` only after its content and corrected paths have been incorporated successfully.
- Do not merge a Designated Root Folder's `DOCMAP.md` into another file, regardless of entry count. If a merged parent also has fewer than 10 entries, continue applying this rule to that parent, unless that parent is itself a DRF.

## Dependency Graph
- Dependency extraction and dependency graph generation are reserved for a future requirement.
- Do not calculate, infer, or validate dependency relationships in the current version.
- Keep the `dependencies` metadata field as an empty list `[]` and mark the dependency graph section as not generated.

## Incremental Update Rules
- Load existing index files if present
- Follow [Run Mode Detection](#run-mode-detection). In incremental mode, detect changed files using only the `detectchanges` scripts (file size comparison).
- Re-summarize only files with changed file size
- For each modified file, compare its existing summary with the summary generated from its current content, then make only the changes needed to keep the summary accurate. Preserve summaries for unchanged files verbatim.
- Remove deleted files
- Update affected folder summaries from their current file and child-folder summaries. Compare each new summary with the existing one and make only the changes needed to reflect the updated content.
- Update the DRF root `DOCMAP.md` and only the affected specialized maps. Compare each existing map with its updated content and make only the necessary changes; leave unaffected maps unchanged.
- Always write or update each folder's `docmap.md` in its real source folder first; apply the Small-Folder Docmap Merge rule only afterward, as a separate post-processing pass across all folders in the DRF's subtree, never as part of generating or incrementally updating an individual folder index
- Rename detection not required
- Do not run a full sweep automatically
- Full sweep is only when explicitly requested by the developer

## Constraints
- No external systems (Jira, GitHub, etc.)
- No embeddings
- No AST parsing
- No call graph
- No bug/issue analysis
- DO NOT TRY TO GENERATE EVERYTHING WITH ONE SCRIPT. Usually Projects are large and the single script generation will fail.

---

# Specialized Repository Navigation Index/Maps

In addition to folder indexes, generate the following cross-cutting indexes when possible.

Use the generated authoritative `DOCMAP.md` and folder-level `docmap.md` files as the source of truth for cross-cutting map generation. Do not re-scan the repository. For `SCHEMA_MAP.md` only, run the applicable `detect_db` script against the DRF and use its output as the authoritative list of source files with database definitions.

Other cross-cutting maps may include only relationships and facts explicitly present in the authoritative docmap hierarchy. Do not perform separate issue, dependency, architecture, or change-impact analysis while generating these maps. If a requested category is not represented in the docmaps, mark it as `Not available in the generated docmaps` rather than inferring or fabricating content.

Generate these maps at each Designated Root Folder (DRF, see "Designated Root Folder (DRF)" above), scoped only to that DRF's own subtree. In a multi-project repository, each DRF gets its own independent set of these files; do not merge or cross-reference maps across sibling DRFs.

## FEATURE_MAP.md

Contains information about the important features of the system.

Feature information containss
- Requirements
- Design
- Source
- Tests
- Documented issues or TODO/FIXME/NOTE markers

## ARCHITECTURE_MAP.md

Contains:

- Architecture overview
- Architectural patterns
- Layer definitions
- Major responsibilities
- Architectural constraints

## TECHNOLOGY_MAP.md

Contains:

- Languages
- Frameworks
- Libraries
- Build tooling
- Version information if discoverable

## TESTING_MAP.md

Contains:

- Test strategy
- Coverage areas
- Feature to test mapping
- References to Test suites
- References to Test plan documents

## CHANGE_IMPACT_MAP.md

Contains:

Common modification scenarios and likely affected files.

Example:

```text
Authentication Change
  -> AuthService.java
  -> UserRepository.java
  -> SessionManager.java
  -> AuthenticationTests.java
```

## SCHEMA_MAP.md
Lists all database tables, views, and indexes defined in the DRF in one place, and maps each to its source file.
Contains : 
- Database schema definitions and relationships.
- Mapping between database tables and application entities.
- Any additional notes or constraints related to the schema.
- Indexing strategy for schema-related files.

Example
```text
Table: User
  Defined in file : <file path relative to the DRF>
  Columns:
    - id: integer, primary key
    - username: varchar(255), unique
    - email: varchar(255), unique
    - password_hash: varchar(255)
  Relationships:
    - has_many: posts
  Foreign keys:
    - user_id -> User.id
  Indexes applied on the table:
    - user_id 

Table: Post
  Columns:
    - id: integer, primary key
    - user_id: integer, foreign key -> User.id
    - title: varchar(255)
    - content: text
  Relationships:
    - belongs_to: user

View : UserPosts 
  SQL Definition:
    - SELECT u.id AS user_id, u.username, u.email, p.id AS post_id, p.title, p.content
      FROM User u
      JOIN Post p ON u.id = p.user_id
  Definition:
    - Combines user information with their associated posts.
```

## Steps
1. ALWAYS Prepare the **indexing operation plan** using the following steps. **Instructions for indexing operation plan creation**

  - Confirm the Designated Root Folder(s) (DRF) for this run with the user; default to the physical repository top when none is specified.
  - Derive the DRF key as described in "DRF memory folder" above. Use the plan template as per `./references/docmap_plan_tmpl.md` to create and update `<project root>/.agents/memory/<DRF-key>/docmap_plan.md`, scoped to that DRF's subtree.
  - Use each DRF's plan to store the indexing operation at granular steps and track its execution progress. Keep merge-staging state under `<project root>/.agents/memory/<DRF-key>/repo-nav/` as well.
  - ALWAYS Get the user's approval on plan BEFORE starting the plan execution. 
  - If the DRF's plan file exists, update it in place.
2. Select the run mode as described in [Run Mode Detection](#run-mode-detection). In incremental mode, before updating each folder run its change detection script:
    - On Windows PowerShell: `./scripts/detectchanges.ps1 <folder-or-docmap-path>/docmap.md`
    - On Bash: `./scripts/detectchanges.sh <folder-or-docmap-path>/docmap.md`
    - Treat the reported list as the authoritative set of files (and new folders) that still need to be considered for docmap generation. Do not derive it with ad-hoc scripts.
    - The script reads the file entries and sizes recorded in the folder-level `docmap.md`, resolves each filename relative to the parent directory of that `docmap.md`, and compares them against the files currently present on disk.
    - Files whose recorded size no longer matches current file size are reported as `MODIFIED`; files present in the docmap but missing from disk are `DELETED`; files present on disk but not listed in the docmap are `ADDED`; newly found folders are reported as `ADDED` with a trailing `/`.
    - Use this output to decide if the folder’s `docmap.md` needs regeneration or a targeted incremental update.
3. In full-baseline mode, use `filelist.ps1`/`filelist.sh` to create the authoritative inventory, including when resuming an interrupted first-time generation. Continue from the plan's recorded progress; do not use `detectchanges` in this mode. In incremental mode, apply the detectchanges workflow to all folders in the DRF subtree.
  - After identifying affected files, update the file summaries and folder summary as needed, then propagate necessary changes to ancestor indexes up to and including that DRF's root `DOCMAP.md`. Compare regenerated summaries with existing summaries and make only the changes needed to reflect current content.
5. For each folder within the current DRF's subtree, starting from the deepest folder and moving upward, do the following:
  1. identify the eligible text files (documents and source code) for this folder from the `detectchanges` output (or `filelist` output when a full inventory is needed) only.
  2. Use that script output and the relevant `docmap.md` as the input set for index generation in each folder; do not list the folder contents any other way.
  3. Generate file summaries. Extract metadata (semantic tags, TODO/FIXME/NOTE) while generating the file summary. File summary must be generated using the LLM summarization.
  4. Generate folder summary.
  5. Use the template as per `./references/folderdocmap_tmpl.md` to generate this folder’s `docmap.md`, and write it immediately to that folder's own location on disk. Do not defer this write and do not redirect it to a staged or cached location. Every folder gets its own written `docmap.md` regardless of how small it is; the Small-Folder Docmap Merge rule is applied later, in step 6, not here.
  6. **Use the 'subagent' to generate and execute steps for individual folder.** Use as many parallel subagents as possible to speedup the process.
6. Only after every folder in the current DRF's subtree has a `docmap.md` written to its real source folder, perform the Small-Folder Docmap Merge rule as a single post-processing pass: evaluate entry counts deepest-folder-first and merge eligible folders into their parents as described in "Small-Folder Docmap Merge" and "Incremental Update Rules".
7. Skip dependency graph generation for now.
8. Generate the **Specialized Repository Navigation Maps** at the current DRF. 
  - Use the docmap information to generate specialized navigation maps that facilitate repository exploration and cross-referencing.
  - Keep these maps consistent with the underlying docmaps. In incremental mode, update only maps affected by the changes; compare their existing content with the updated content and make only the necessary changes.
  - To generate `SCHEMA_MAP.md`, run `./scripts/detect_db.ps1 <DRF>` on Windows PowerShell or `./scripts/detect_db.sh <DRF>` on Bash. Treat the script's output as the authoritative list of files with table, view, or index definitions; do not discover additional source files by scanning. Read only the listed files to document each defined table's schema and relationships, each view's SQL definition, and each index's definition. Map every object to its defining file using a path relative to the DRF. Include entity mappings and schema constraints when supported by the source; do not infer or fabricate missing details. If the script reports no database definitions, do not scan source files for candidates.
9. Use the template as per `./references/rootdocmap_tmpl.md` to generate (and/or update) the current DRF's root `DOCMAP.md`. Always update that DRF's root index even if you are only updating some specific subfolder of the project. Create/Update the root `DOCMAP.md` ONLY after "Small-Folder Docmap Merge" is completed.
10. Review and validate the generated `SCHEMA_MAP.md`, root `DOCMAP.md`, and folder-level `docmap.md` files to ensure accuracy and completeness.
11. Ensure the project-root `AGENTS.md` contains instructions for using docmaps effectively. If it exists, review and update its docmap guidance; otherwise create it. Use `references\agents_tmpl.md` as the text template to add to `AGENTS.md`, not as instructions to copy verbatim about editing the file. Replace the path and scope placeholders with the actual docmap entries:
    - In **Project Root Docmap**, include the project-wide `DOCMAP.md` only if it exists.
    - In **Root Docmaps of Designated Root Folders**, include every DRF's root `DOCMAP.md`, using paths relative to the project root. Use instructions from `references\ripgrepsearch.md` as a guide.
    - The project-wide root docmap and DRF root docmaps may coexist. If the project root is itself a DRF, its `DOCMAP.md` serves both roles and should be listed only once.
    - Remove unused placeholder entries and any empty listing sections when applying the template.
12. After each plan-execution step, including baseline, incremental, and resumed runs, append an entry to `<project root>/.agents/memory/<DRF-key>/docmap_plan_log.md`. Create the file from `./references/docmap_plan_log_tmpl.md` if it does not exist. Log entries are append-only: do not edit or remove existing entries. Update the log's `updated_at` metadata when appending. Execution log entries are stored only in this sibling `docmap_plan_log.md`; never put or copy them into `docmap_plan.md`. When resuming an interrupted run, read the sibling `docmap_plan_log.md` (only if neccessary) along with `docmap_plan.md`, so new entries are appended without altering prior entries.
13. If multiple DRFs were confirmed in Step 1, repeat Steps 2–12 for each remaining DRF.
14. After all selected DRFs are complete, create or update the physical project-root `DOCMAP.md` as the repository-wide overview, combining high-level summaries and links to each DRF root `DOCMAP.md` and its cross-navigation maps. Base it only on the generated DRF indexes. If the physical project root is itself a DRF, do not create a duplicate index; ensure its existing `DOCMAP.md` serves both purposes.

# Confidence Rules

Only state information that can be supported by repository evidence.

When uncertainty exists:

```yaml
confidence: low
```

When supported by multiple sources:

```yaml
confidence: high
```

Never fabricate architecture, requirements, dependencies, or business purpose.

---

# Success Criteria

The generated indexes/docmaps are successful when a coding agent can:

1. Understand a project's purpose from its Designated Root Folder's `DOCMAP.md`
2. Navigate to relevant modules without scanning the entire repository
3. Locate implementation files faster
4. Understand feature ownership
5. Assess change impact
6. Discover related tests and requirements
7. Determine likely modification locations
8. Coding Agents will use progressive disclosure to avoid unnecessary file reads
9. In a multi-project repository, identify the correct Designated Root Folder for a task without reading unrelated sibling projects' docmaps
