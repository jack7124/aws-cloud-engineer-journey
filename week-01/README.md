# Week 01 — AWS Cloud Fundamentals and Account Setup

I started with a practical question about shared responsibility. If AWS protects the underlying infrastructure, who controls access to my resources and watches the bill? Those decisions were mine.

## Account setup

I separated everyday IAM access from root account administration. An IAM user can still have administrative permissions, so the policies attached to that identity matter as much as the sign-in method. MFA adds another check if a password is exposed.

I also set up a budget. A notification gives me a reason to investigate usage, but it doesn't stop running resources.

[Root MFA status](screenshots/aws-mfa.jpg) · [Budget configuration](screenshots/aws-budget.jpg)



---

[Portfolio](../README.md) · [Week 02 →](../week-02/README.md)
