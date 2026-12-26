import json
import subprocess
from pathlib import Path

def prepareworktree(instance, clone_path, wt_path ):
    print("Preparing worktree at:", wt_path)

    wt_path = Path(wt_path)
                
    if wt_path.exists():
            subprocess.run(
                [
                    "git",
                    "-C",
                    str(wt_path),
                    "checkout",
                    "--detach",
                    instance["base_commit"]
                ],
                check=True
            )
    else:
        #Path(wt_path).parent.mkdir(parents=True, exist_ok=True)
        print("Creating worktree at:", wt_path)
        subprocess.run(
            [
                "git",
                "-C",
                str(Path(clone_path)),
                "worktree",
                "add",
                "--detach",
                str(wt_path.absolute()),
                instance["base_commit"]
            ],
            check=True
        )

def prepare_repo():
    instance = json.loads(
        Path("benchmark/instance.json").read_text()
    )
    
    repo_url = (
        "https://github.com/"
        + instance["repo"]
        + ".git"
    )

    clone_path = f"./clone/{instance['repo']}"
    wt_path = f"./repo/{instance['repo']}"
    wt_nav_path = f"./repo_nav/{instance['repo']}"

    if not Path(clone_path).exists():
        subprocess.run(
            ["git", "clone", repo_url, clone_path],
            check=True
        )

    prepareworktree(instance, clone_path, wt_path)
    prepareworktree(instance, clone_path, wt_nav_path)

    print("Repository prepared at:", instance["base_commit"])

if __name__ == "__main__":
    prepare_repo()
