-- Run in a Databricks SQL editor as a metastore admin, after the storage credential exists.
-- Replace <lake-bucket> with the `lake_bucket` Terraform output and <env> with dev or prod.

CREATE EXTERNAL LOCATION IF NOT EXISTS mobility_lake_<env>
  URL 's3://<lake-bucket>/'
  WITH (STORAGE CREDENTIAL mobility_uc_<env>);

CREATE CATALOG IF NOT EXISTS mobility_<env>
  MANAGED LOCATION 's3://<lake-bucket>/mobility_<env>';

CREATE SCHEMA IF NOT EXISTS mobility_<env>.bronze;
CREATE SCHEMA IF NOT EXISTS mobility_<env>.silver;
CREATE SCHEMA IF NOT EXISTS mobility_<env>.gold;

-- Landing zone as an external location (Auto Loader reads from here)
CREATE EXTERNAL LOCATION IF NOT EXISTS mobility_landing_<env>
  URL 's3://<landing-bucket>/'
  WITH (STORAGE CREDENTIAL mobility_uc_<env>);
