# Takes the stock cassandra.yaml and sets the TLS blocks (comments in the file are lost)
# NOTE: client "optional": True lets plain (non-TLS) clients connect on 9042 too, needed for cassandra-web. DEV ONLY.
import yaml
c = yaml.safe_load(open("cassandra.default.yaml"))
ks = dict(keystore="/etc/cassandra/certs/keystore.p12", keystore_password="changeit",
          truststore="/etc/cassandra/certs/truststore.p12", truststore_password="changeit",
          protocol="TLS")
c["server_encryption_options"] = {"internode_encryption": "all", "require_client_auth": True, **ks}
c["client_encryption_options"] = {"enabled": True, "optional": True, "require_client_auth": False, **ks}
# The image entrypoint fills these in via sed, but only if the keys exist uncommented
# (safe_dump drops the stock "# broadcast_rpc_address:" comment line, so add them back)
c.setdefault("broadcast_rpc_address", "172.28.0.10")
c.setdefault("broadcast_address", "172.28.0.10")
yaml.safe_dump(c, open("cassandra.yaml", "w"), sort_keys=False)
print("cassandra.yaml written")
