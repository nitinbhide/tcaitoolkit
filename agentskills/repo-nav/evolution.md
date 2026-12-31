# Evolution of repo-nav

Updated till 2026-12-13

## Milestone 1 : 2026-09-10
Renamed the repo-indexer skill to repo-nav and established its focus on helping coding agents navigate repositories through generated maps.

## Milestone 2 : 2026-09-11
Expanded navigation beyond folder indexes with specialized cross-cutting maps for features, architecture, technology, testing, and change impact.

## Milestone 3 : 2026-09-13
Introduced a persistent indexing plan to track folder processing, merge decisions, and progress across full or incremental runs, including pause and restart.

## Milestone 4 : 2026-09-17
Added authoritative file inventory and docmap-based change-detection scripts, making scans and incremental updates more predictable than ad hoc commands.

## Milestone 5 : 2026-09-23
Added Designated Root Folders so multiple projects in a monorepo can be indexed independently, each with its own root map and navigation maps.

## Milestone 6 : 2026-10-19
Centralized shared file-inventory logic across platform scripts and added database-definition detection to support generating SCHEMA_MAPs from docmap information.

## Milestone 7 : 2026-11-20
Improved incremental updates to avoid broad summary changes and made directory queues more reliable and depth-ordered for docmap analysis.

## Milestone 8 : 2026-12-13
Tightened Designated Root Folder boundaries to protect out-of-scope folders and corrected change detection when ripgrep reports no matches.
