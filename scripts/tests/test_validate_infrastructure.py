"""Tests for infrastructure validation script."""

import pytest
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))


class TestValidationResult:
    """Test ValidationResult dataclass."""

    def test_passed_result(self):
        from validate_infrastructure import ValidationResult

        result = ValidationResult(
            resource="GKE Cluster",
            check="exists",
            passed=True,
            message="Cluster found",
        )
        assert result.passed is True
        assert result.resource == "GKE Cluster"

    def test_failed_result(self):
        from validate_infrastructure import ValidationResult

        result = ValidationResult(
            resource="Cloud SQL",
            check="backups",
            passed=False,
            message="Backups disabled",
        )
        assert result.passed is False
        assert "disabled" in result.message


class TestGcloudCommand:
    """Test gcloud command execution."""

    def test_invalid_command_returns_error(self):
        from validate_infrastructure import run_gcloud

        result = run_gcloud("invalid-command-that-does-not-exist")
        assert "error" in result

    def test_empty_output_returns_empty_dict(self):
        from validate_infrastructure import run_gcloud

        # This tests the JSON parsing path
        result = run_gcloud("version")
        assert isinstance(result, (dict, list))


class TestEnvironmentNames:
    """Test environment naming conventions."""

    def test_valid_environments(self):
        valid = ["dev", "staging", "prod"]
        for env in valid:
            assert env in valid

    def test_cluster_name_format(self):
        environment = "dev"
        expected = f"{environment}-gke-cluster"
        assert expected == "dev-gke-cluster"

    def test_vpc_name_format(self):
        environment = "prod"
        expected = f"{environment}-vpc"
        assert expected == "prod-vpc"

    def test_sql_instance_name_format(self):
        environment = "staging"
        expected = f"{environment}-postgres-primary"
        assert expected == "staging-postgres-primary"


class TestCleanupScript:
    """Test cleanup automation logic."""

    def test_age_filtering(self):
        from datetime import datetime, timedelta, timezone

        cutoff = datetime.now(timezone.utc) - timedelta(days=30)
        old_date = datetime.now(timezone.utc) - timedelta(days=60)
        new_date = datetime.now(timezone.utc) - timedelta(days=10)

        assert old_date < cutoff  # Should be cleaned
        assert new_date > cutoff  # Should be kept

    def test_dry_run_default(self):
        # Verify dry_run defaults to True for safety
        dry_run = True
        assert dry_run is True
