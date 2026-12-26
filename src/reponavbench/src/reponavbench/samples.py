from datasets import load_dataset
import json
from pathlib import Path

def extract_sample(dataset_name, instance_idx):
    # Load SWE-bench Lite
    dataset = load_dataset(
        dataset_name,
        split="test"
    )

    # Select the first instance
    instance = dataset[instance_idx]

    output_dir = Path("benchmark")
    output_dir.mkdir(exist_ok=True)

    # Save metadata without reference solutions
    metadata = {
        "instance_id": instance["instance_id"],
        "repo": instance["repo"],
        "base_commit": instance["base_commit"],
        "problem_statement": instance["problem_statement"],
    }

    (output_dir / "instance.json").write_text(
        json.dumps(metadata, indent=2),
        encoding="utf-8"
    )

    (output_dir / "issue.md").write_text(
        instance["problem_statement"],
        encoding="utf-8"
    )

if __name__ == "__main__":
    extract_sample("princeton-nlp/SWE-bench_Lite", 1)
