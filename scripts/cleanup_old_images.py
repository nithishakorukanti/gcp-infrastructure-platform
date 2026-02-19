#!/usr/bin/env python3
"""
Cleanup automation script.
Removes old container images from Artifact Registry to reduce storage costs.
"""

import json
import subprocess
import sys
from datetime import datetime, timedelta, timezone


def run_gcloud(command: str) -> list:
    """Execute gcloud command and return parsed JSON."""
    try:
        result = subprocess.run(
            f"gcloud {command} --format=json",
            shell=True,
            capture_output=True,
            text=True,
            timeout=60,
        )
        if result.returncode != 0:
            print(f"Error: {result.stderr.strip()}")
            return []
        return json.loads(result.stdout) if result.stdout.strip() else []
    except (subprocess.TimeoutExpired, json.JSONDecodeError) as e:
        print(f"Error: {e}")
        return []


def list_old_images(
    project_id: str, repository: str, region: str, max_age_days: int
) -> list[dict]:
    """List container images older than max_age_days."""
    cutoff = datetime.now(timezone.utc) - timedelta(days=max_age_days)
    location = f"{region}-docker.pkg.dev/{project_id}/{repository}"

    images = run_gcloud(
        f"artifacts docker images list {location} "
        f"--include-tags --sort-by=~UPDATE_TIME"
    )

    old_images = []
    for image in images:
        update_time = image.get("updateTime", "")
        if update_time:
            image_time = datetime.fromisoformat(update_time.replace("Z", "+00:00"))
            if image_time < cutoff:
                old_images.append(image)

    return old_images


def delete_images(images: list[dict], dry_run: bool = True) -> int:
    """Delete old images. Returns count of deleted images."""
    deleted = 0
    for image in images:
        digest = image.get("version", "")
        package = image.get("package", "")

        if not digest or not package:
            continue

        if dry_run:
            print(f"  [DRY RUN] Would delete: {package}@{digest}")
        else:
            result = subprocess.run(
                f"gcloud artifacts docker images delete {package}@{digest} --quiet",
                shell=True,
                capture_output=True,
                text=True,
            )
            if result.returncode == 0:
                print(f"  Deleted: {package}@{digest}")
                deleted += 1
            else:
                print(f"  Failed to delete: {package}@{digest} - {result.stderr}")

    return deleted


def main():
    if len(sys.argv) < 3:
        print(
            "Usage: python cleanup_old_images.py <project_id> <repository> "
            "[--region=europe-west2] [--max-age=30] [--apply]"
        )
        sys.exit(1)

    project_id = sys.argv[1]
    repository = sys.argv[2]

    region = "europe-west2"
    max_age_days = 30
    dry_run = True

    for arg in sys.argv[3:]:
        if arg.startswith("--region="):
            region = arg.split("=")[1]
        elif arg.startswith("--max-age="):
            max_age_days = int(arg.split("=")[1])
        elif arg == "--apply":
            dry_run = False

    print(f"Scanning {repository} in {project_id} for images older than {max_age_days} days")
    mode = "DRY RUN" if dry_run else "APPLY"
    print(f"Mode: {mode}")
    print("-" * 50)

    old_images = list_old_images(project_id, repository, region, max_age_days)
    print(f"Found {len(old_images)} images to clean up")

    if old_images:
        deleted = delete_images(old_images, dry_run=dry_run)
        print(f"\n{'Would delete' if dry_run else 'Deleted'}: {deleted} images")
    else:
        print("No old images found.")


if __name__ == "__main__":
    main()
