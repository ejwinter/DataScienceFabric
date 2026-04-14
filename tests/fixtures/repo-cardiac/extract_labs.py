# Lab extraction for cardiac studies
# Pulls BMP and CBC panels for a given cohort
# Input: cohort_ids.csv in sensitive/ (must contain pat_mrn_id column)
# Output: labs_extract.csv in results/

import pandas as pd
from google.cloud import bigquery


def extract_labs(
    project_id: str,
    dataset: str,
    cohort_ids_path: str,
    output_path: str,
) -> None:
    """Extract BMP and CBC lab panels for a cohort from BigQuery.

    Args:
        project_id: GCP project ID (e.g., 'qhs-research-prod')
        dataset: BigQuery dataset name (e.g., 'clarity_extract')
        cohort_ids_path: Path to CSV with pat_mrn_id column
        output_path: Destination path for output CSV
    """
    client = bigquery.Client(project=project_id)
    cohort = pd.read_csv(cohort_ids_path)
    mrn_list = ', '.join(f"'{m}'" for m in cohort['pat_mrn_id'])
    # NOTE: IN-list approach works for small cohorts (<10k MRNs).
    # For larger cohorts, consider uploading to a temp table and JOINing.

    query = f"""
    SELECT
        lab.pat_mrn_id,
        lab.lab_date,
        lab.component_name,
        lab.ord_value,
        lab.reference_unit
    FROM `{project_id}.{dataset}.labs` lab
    WHERE lab.pat_mrn_id IN ({mrn_list})
      AND lab.panel_name IN ('BMP', 'CBC')
    """
    df = client.query(query).to_dataframe()
    df.to_csv(output_path, index=False)


if __name__ == '__main__':
    extract_labs(
        project_id='qhs-research-prod',
        dataset='clarity_extract',
        cohort_ids_path='sensitive/cohort_ids.csv',
        output_path='results/labs_extract.csv',
    )
