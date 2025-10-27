##
# this is something you literally copy and paste from the web UI in splunk
##

# Download the installation package for an Edge Processor instance

curl "https://192.168.2.156:8089/servicesNS/-/splunk_pipeline_builders/dmx/packages/splunk-edge/v0.1.301-fb5e0c5e-20250404t180911/linux-amd64/splunk-edge.tar.gz" -O -k

# Validate the package
export SPLUNK_EDGE_PACKAGE_CHECKSUM=$(echo "$(sha256sum splunk-edge.tar.gz)" | cut -d " " -f 1)

if [[ "$SPLUNK_EDGE_PACKAGE_CHECKSUM" != "4f3f0f07c9a8fe1b00f5804d0d16547ce034007411a26dccacdcafc8148fb09e" ]]; \

then \
# Report if the package is invalid
echo "The installation package is invalid. The download did not complete as expected. Try downloading the package again."; \

else \
# Extract the installation package. This command creates an installation directory named "splunk-edge" in your current working directory.
tar -xvzf splunk-edge.tar.gz

# Create a configuration file that determines which url, environment, tenant, and Edge Processor cluster the instance gets associated with
echo "url: https://192.168.2.156:8089/servicesNS/nobody/splunk_pipeline_builders/tenant/agent-management" > ./splunk-edge/etc/config.yaml
echo "groupId: 1a44a1bf-a610-4048-91b5-fa23ea27c463" >> ./splunk-edge/etc/config.yaml
echo "env: production" >> ./splunk-edge/etc/config.yaml
echo "settings: " >> ./splunk-edge/etc/config.yaml
echo "  disableServerCertValidation: true" >> ./splunk-edge/etc/config.yaml

# Create a token file containing the authentication token that allows the Edge Processor instance to connect to Splunk
echo "eyJraWQiOiJzcGx1bmsuc2VjcmV0IiwiYWxnIjoiSFM1MTIiLCJ2ZXIiOiJ2MiIsInR0eXAiOiJzdGF0aWMifQ.eyJpc3MiOiJwYXVsIGZyb20gdGhpbmtwYWQiLCJzdWIiOiJwYXVsIiwiYXVkIjoiZXAtaW5zdGFuY2UiLCJpZHAiOiJTcGx1bmsiLCJqdGkiOiIzMGY3MjJhNjQ5YzdlMmE0NGI0NTc0YzFkM2E1M2JhNjI5Yzk5NzgzYzk5NTZiNjYwZWFiMDRkMjgzMzhiMTdmIiwiaWF0IjoxNzU5MTU4Mzc0LCJleHAiOjE3NjE3NTAzNzQsIm5iciI6MTc1OTE1ODM3NH0.eplba0ybYvIO6Rn-C9OSQQRa_XXgSo8ZAJwPFee7HFwdk2-h4ja_y9RiDOXOzD8Sf17YM6siGjj6m9Z3agC8yA" > splunk-edge/var/token

# Install the Edge Processor instance
mkdir -p ./splunk-edge/var/log
./splunk-edge/bin/splunk-edge run

fi
