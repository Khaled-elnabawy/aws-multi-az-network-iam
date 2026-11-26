# Least-privilege explanation
- The role can only be assumed by EC2 (trust policy), not by users or other services.
- Allowed actions: s3:GetObject (read objects) and s3:ListBucket (list). No write/delete.
- GetObject is limited to arn:aws:s3:::<bucket>/<prefix>*, not the whole bucket.
- ListBucket is limited with a condition (s3:prefix) so only the prefix can be listed.
- No wildcard actions or resources; tests fail if one is added.
- No access keys in code: the instance receives temporary credentials from its role.
