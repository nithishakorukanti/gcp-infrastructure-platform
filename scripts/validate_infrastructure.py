#!/usr/bin/env python3
"""
Infrastructure validation script.
Verifies that provisioned GCP resources match expected configuration.
"""

import json
import subprocess
import sys
from dataclasses import dataclass
from typing import Optional


@dataclass
class ValidationResult:
    resource: str
    check: str
    passed: bool
    message: str


def run_gcloud(command: str) -> dict:
    """Execute a gcloud command and return parsed JSON output."""
    try:
        result = subprocess.run(
            f"gcloud {command} --format=json",
            shell=True,
            capture_output=True,
            text=True,
            timeout=30,
        )
        if result.returncode != 0:
            return {"error": result.stderr.strip()}
        return json.loads(result.stdout) if result.stdout.strip() else {}
    except subprocess.TimeoutExpired:
        return {"error": "Command timed out"}
    except json.JSONDecodeError:
        return {"error": "Invalid JSON response"}


def validate_gke_cluster(
    project_id: str, region: str, environment: str
) -> list[ValidationResult]:
    """Validate GKE cluster configuration."""
    results = []
    cluster_name = f"{environment}-gke-cluster"

    cluster = run_gcloud(
        f"container clusters describe {cluster_name} "
        f"--region={region} --project={project_id}"
    )

    if "error" in cluster:
        results.append(
            ValidationResult(
                "GKE Cluster", "exists", False, f"Cluster not found: {cluster['error']}"
            )
        )
        return results

    results.append(
        ValidationResult("GKE Cluster", "exists", True, f"Cluster {cluster_name} found")
    )

    # Check Workload Identity
    wi_pool = cluster.get("workloadIdentityConfig", {}).get("workloadPool", "")
    wi_enabled = wi_pool != ""
    results.append(
        ValidationResult(
            "GKE Cluster",
            "workload_identity",
            wi_enabled,
            f"Workload Identity: {'enabled' if wi_enabled else 'disabled'}",
        )
    )

    # Check private cluster
    private = cluster.get("privateClusterConfig", {}).get("enablePrivateNodes", False)
    results.append(
        ValidationResult(
            "GKE Cluster",
            "private_nodes",
            private,
            f"Private nodes: {'enabled' if private else 'disabled'}",
        )
    )

    # Check network policy
    np_enabled = cluster.get("networkPolicy", {}).get("enabled", False)
    results.append(
        ValidationResult(
            "GKE Cluster",
            "network_policy",
            np_enabled,
            f"Network policy: {'enabled' if np_enabled else 'disabled'}",
        )
    )

    return results


def validate_cloud_sql(
    project_id: str, environment: str
) -> list[ValidationResult]:
    """Validate Cloud SQL instance configuration."""
    results = []
    instance_name = f"{environment}-postgres-primary"

    instance = run_gcloud(
        f"sql instances describe {instance_name} --project={project_id}"
    )

    if "error" in instance:
        results.append(
            ValidationResult(
                "Cloud SQL", "exists", False, f"Instance not found: {instance['error']}"
            )
        )
        return results

    results.append(
        ValidationResult("Cloud SQL", "exists", True, f"Instance {instance_name} found")
    )

    # Check backups enabled
    backup = (
        instance.get("settings", {})
        .get("backupConfiguration", {})
        .get("enabled", False)
    )
    results.append(
        ValidationResult(
            "Cloud SQL",
            "backups",
            backup,
            f"Backups: {'enabled' if backup else 'disabled'}",
        )
    )

    # Check private IP only
    ip_config = instance.get("settings", {}).get("ipConfiguration", {})
    private_only = not ip_config.get("ipv4Enabled", True)
    results.append(
        ValidationResult(
            "Cloud SQL",
            "private_network",
            private_only,
            f"Private networking: {'enabled' if private_only else 'public IP exposed'}",
        )
    )

    return results


def validate_vpc(
    project_id: str, environment: str
) -> list[ValidationResult]:
    """Validate VPC network configuration."""
    results = []
    vpc_name = f"{environment}-vpc"

    network = run_gcloud(
        f"compute networks describe {vpc_name} --project={project_id}"
    )

    if "error" in network:
        results.append(
            ValidationResult(
                "VPC", "exists", False, f"VPC not found: {network['error']}"
            )
        )
        return results

    results.append(
        ValidationResult("VPC", "exists", True, f"VPC {vpc_name} found")
    )

    # Check custom mode (not auto)
    auto_create = network.get("autoCreateSubnetworks", True)
    results.append(
        ValidationResult(
            "VPC",
            "custom_mode",
            not auto_create,
            f"Custom subnet mode: {'yes' if not auto_create else 'no (auto-create)'}",
        )
    )

    return results


def main():
    if len(sys.argv) < 3:
        print("Usage: python validate_infrastructure.py <project_id> <environment>")
        print("Example: python validate_infrastructure.py lbg-platform-dev dev")
        sys.exit(1)

    project_id = sys.argv[1]
    environment = sys.argv[2]
    region = sys.argv[3] if len(sys.argv) > 3 else "europe-west2"

    print(f"Validating infrastructure for {environment} in {project_id}")
    print("=" * 60)

    all_results: list[ValidationResult] = []

    all_results.extend(validate_vpc(project_id, environment))
    all_results.extend(validate_gke_cluster(project_id, region, environment))
    all_results.extend(validate_cloud_sql(project_id, environment))

    passed = sum(1 for r in all_results if r.passed)
    failed = sum(1 for r in all_results if not r.passed)

    for result in all_results:
        status = "PASS" if result.passed else "FAIL"
        print(f"  [{status}] {result.resource} / {result.check}: {result.message}")

    print("=" * 60)
    print(f"Results: {passed} passed, {failed} failed, {len(all_results)} total")

    sys.exit(0 if failed == 0 else 1)


if __name__ == "__main__":
    main()
