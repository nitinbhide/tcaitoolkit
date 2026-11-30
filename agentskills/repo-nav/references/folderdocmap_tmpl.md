---
folder: "<relative/path>"
generated_on: "<timestamp>"
num_files: <integer>
semantic_tags: [<tags>]
todos_present: <true/false>
dependencies: [<moduleA>, <moduleB>, ...]
format : 1.1
---

# Folder Overview

## Purpose

<Why the folder exists. >.

## Major Responsibilities

<What functionality is implemented>

## Technology Notes

<Frameworks and technologies. Document only technologies that are unique to this folder>

# Folder Navigation

## Merged Child Folders
`docmap.md` of following child folders are merged in this file.

- `<child1>` : <one short paragraph summary of contents of files in "child1" folder>
- `<child2>` : <one short paragraph summary of contents of files in "child2" folder>

(Repeat for all merged folders)

## Files
- `<filename1>` (Size : <file size in bytes>): <one short paragraph summary of content of "filename1">
    - Tags: [<tags>]
    - Database: [<include only when this file defines tables, views, or indexes; list only their names, never objects merely queried or used; omit this subsection when none are defined; do not include schemas or view definitions>]
    - TODO/FIXME/NOTE: <include only when there is a TODO/FIXME/NOTE>
        - <Mardown List of TODO/FIXME/NOTE Items. Copy the actual item  content from the `filename1`>

- `<filename2>` (Size : <file size in bytes>) : <one short paragraph summary of content of "filename2">
    - Tags: [<tags>]
    - Database: [<include only when this file defines tables, views, or indexes; list only their names, never objects merely queried or used; omit this subsection when none are defined; do not include schemas or view definitions>]
    - TODO/FIXME/NOTE: <include only when there is a TODO/FIXME/NOTE>
        - <Mardown List of TODO/FIXME/NOTE Items. Copy the actual item content from the `filename2`>

(Repeat for all files)

---


## Links Child Folder docmaps 
- `<child1>/docmap.md` — <short concise summary of content of the folder "child1" >
- `<child2>/docmap.md` — <short summary of content of the folder "child2">

# Related Features

<Business features related to functionality in this folder>

# Agent Guidance

## Read When

Situations where agent should read files in this folder.

## Modify When

Situations where agent should modify files in this folder.

## Avoid Modifying When

Situations where modifications are unlikely to be required.
