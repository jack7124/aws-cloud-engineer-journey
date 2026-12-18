# Recovering a deleted listing

[Capstone](../README.md) · [Recovery configuration](../terraform/recovery.tf) · [Recorded seconds](recovery-timings.txt)

I tested whether I could recover a specific row while the API continued to use the original database. A healthy target could still be missing that row.

```mermaid
flowchart TD
    A[Insert synthetic listing] --> B[Read through API]
    B --> C[Wait for encrypted snapshot]
    C --> D[Delete test row on source]
    D --> E[Confirm source miss]
    E --> F[Restore separate private instance]
    F --> G[Query copy through port 3308]
    C -.-> F
    style C fill:#ffdfaa,color:#152536
    style G fill:#c6eedf,color:#152536
```

## Drill procedure

Use a disposable database and an authorized write session on port 3307. Verify the endpoint and stop if the test ID already exists. Never grant the API user write privileges.

```sql
INSERT INTO propertylite.rets_property
  (L_ListingID, L_City, L_State, L_SystemPrice, YearBuilt, L_Status)
VALUES ('DR_TEST_001', 'Ann Arbor', 'MI', 315000, 2026, 'Recovery Test');
COMMIT;
```

1. I verified the committed row through `GET /properties/DR_TEST_001`. Set `enable_snapshot = true` with restore disabled. Review the plan for a **new** manual snapshot. An existing snapshot won't refresh just because the data changed.
2. After the encrypted snapshot became available, I deleted only the synthetic row from the source and confirmed its absence. Check the query below for no rows and the API for a 404.
3. Keep the snapshot enabled and set `enable_restore = true`. Review and apply the change for the separate private instance. Both flags are required. Keep the original endpoint in the application secret.
4. I opened a second SSM session to `restored_rds_address` on local port 3308. I compared all six fields against the insert using the same SELECT on each connection.

```sql
-- Source only, after checking the snapshot and test record
DELETE FROM propertylite.rets_property
WHERE L_ListingID = 'DR_TEST_001' AND L_Status = 'Recovery Test';
SELECT ROW_COUNT() AS deleted_records;
COMMIT;
```

```sql
SELECT L_ListingID, L_City, L_State, L_SystemPrice, YearBuilt, L_Status
FROM propertylite.rets_property WHERE L_ListingID = 'DR_TEST_001';
```

## Evidence from the drill

I compared the [original API response](../screenshots/reviewed/test-listing.png) with the restored row. Between those checks, I confirmed the [encrypted snapshot was available](../screenshots/reviewed/encrypted-snapshot.png) and verified that deleting one row left zero matches on the source.

![Source query showing zero remaining rows and HTTP 404 for the synthetic listing](../screenshots/reviewed/source-deletion.png)

The [instance comparison](../screenshots/reviewed/database-comparison.png) shows both databases available at the same time. The query below is the check that established data recovery.

![Restored DR_TEST_001 listing with matching fields and recorded recovery intervals](../screenshots/reviewed/verified-recovery.png)

## Time to a verified read

| Interval | Seconds | Elapsed |
|---|---:|---:|
| Snapshot creation before deletion | 248 | 4m 08s |
| Restore request to database availability | 670 | 11m 10s |
| Availability to verified query | 209 | 3m 29s |
| **Restore request to verified query** | **879** | **14m 39s** |

The 879 seconds include the 670 seconds of restoration. An RTO is the target time to resume service. I measured database recovery through a read, leaving endpoint changes, task replacement and application cutover untested. An RPO specifies acceptable data loss in time. The snapshot captures an earlier point, so later writes would need reconciliation. Recovering this row says nothing about zero data loss.

Close the second tunnel, disable restore first and review removal of the copy. Retain the snapshot until the recovery evidence and retention decision are settled. Disabling the snapshot also removes the restore dependency from the configuration.
