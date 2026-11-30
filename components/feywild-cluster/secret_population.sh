#!/bin/bash

# the kubernetes sdk used by the operator does base64 wrapping, no need to do it ourselves
#clouds_yaml=$(base64 --wrap 0 clouds.yaml)

# since the plusserver endpoints use publicly trusted certs, we don't need to explicitly provide the certificate, unless we wanted to pin
# to some specific CA (don't see a need to complicate the setup for that; the certificate is letsencrypt managed, so it changes often)
#api_cert=$(openssl s_client -showcerts -servername prod3.api.pco.get-cloud.io -connect prod3.api.pco.get-cloud.io:5000 </dev/null 2>/dev/null | base64 --wrap 0)
#bao kv put -mount=kv nekropolis/cluster-api/feywild-cluster-credentials clouds_yaml=@<(echo $clouds_yaml) api_cert=@<(echo $api_cert)


#bao kv put -mount=kv nekropolis/cluster-api/feywild-cloud-config clouds_yaml=@<(echo $clouds_yaml)
bao kv put -mount=kv nekropolis/cluster-api/feywild-cloud-config clouds_yaml=@clouds.yaml
