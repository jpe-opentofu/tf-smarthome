# Smart-home policy configuration

The `tf-smarthome` Terrakube workspace manages smart-home firewall groups and
policies. Its private desired-state document is read from S3 at plan time; keep
real addresses and network names in that private object, not in this repository.

Terrakube supplies the cloud hostname and organization through
`TF_CLOUD_HOSTNAME` and `TF_CLOUD_ORGANIZATION`. Vault and object-storage paths,
credentials, and the desired-state bucket and key are runtime variables.

Local validation is backend-free:

```bash
tofu init -backend=false
tofu validate
```
