# Week 02 — IAM and Security Foundations

I had managed group permissions on a NAS before. In IAM, I had to learn how precisely the resource in a policy needs to match the operation.

## Troubleshooting an implicit deny

I attached a [customer-managed policy](s3-test-policy.json) to a test user. The IAM simulator denied the object operation even though I had named the right bucket. The bucket ARN identifies the bucket itself. Appending `/*` matched the object keys underneath it.

The policy allows `s3:GetObject` and `s3:PutObject` on those objects. It grants neither bucket listing nor deletion, so it cannot perform a complete copy-and-delete move by itself. An explicit deny elsewhere still wins.

I chose an identity policy that can be reused after the test user is removed. A bucket policy would attach to the resource instead.



---

[Portfolio](../README.md) · [Week 03 →](../week-03/README.md)
