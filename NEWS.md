# omicscurated 1.0.0

* Task API: `tasks()` (registry of 70 cohort x task x outcome rows in the full build, 65 bundled),
  `loadtask()`, `taskframe()` and `mcarmask()`. Tasks: classification (subtype), regression (age),
  survival (PFI primary, OS), clustering, imputation. `path =` reads a curating-omics artifacts
  folder instead of the bundled data (Pan-cancer, standard tier).
* Anonymised features: the MLOmics feature names of `gsgbm`, `gslgg`, `gsov` and their `imp*`
  twins do not belong to their values (audit in the data descriptor); their features are now
  `f00001`, ... with the MLOmics names in `omicscurated_featuremap`. Values are unchanged.
* New `omicscurated_labels`: subtype and cancer-type names, with a `verified` flag; GS-LGG names
  withheld (the MLOmics sheet contradicts survival).
* `omicscurated_tasks`, `omicscurated_labels` and `omicscurated_featuremap` bundled; the
  imputation cohorts are documented as complete matrices (masking is the user's step).

# omicscurated 0.1.0

* First release. Bundles the `teaching` feature tier for the MLOmics datasets
  built by `curating-omics` (commit recorded in `omicscurated_manifest`).
* Source: MLOmics `AIBIC/MLOmics` @ `4bfee25b63781c5cce1acaf64f8cbf3d51f02b12`
  (CC-BY-4.0); survival from TCGA-CDR (Liu et al. 2018).
* Zenodo DOI for the `standard` tier: _pending deposit_.
