# Week 04 — Storage and Databases

I compared storage by access pattern. Photos fit object storage, filtering listings by city suits SQL, and a known listing ID lets me use one DynamoDB key lookup.

My [decision guide](decision-guide.md) compares S3, EBS, EFS, RDS and DynamoDB. I removed the database resources during cleanup and rebuilt them for [Week 07](../week-07/README.md). That made data preparation time part of my deployment planning.

---

[Portfolio](../README.md) · [Week 05 →](../week-05/README.md)
