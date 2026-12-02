FROM ubuntu:24.04
ARG DEBIAN_FRONTEND=noninteractive
ARG RUNNER_VERSION
ARG RUNNER_SHA256
ARG AZURE_CLI_PACKAGE_VERSION

RUN test -n "$RUNNER_VERSION" && test -n "$RUNNER_SHA256" && test -n "$AZURE_CLI_PACKAGE_VERSION" \
    && apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git jq gnupg python3 python3-venv \
    && install -d -m 0755 /etc/apt/keyrings \
    && curl --fail --location https://packages.microsoft.com/keys/microsoft.asc \
       | gpg --dearmor -o /etc/apt/keyrings/microsoft.gpg \
    && chmod 0644 /etc/apt/keyrings/microsoft.gpg \
    && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ noble main" \
       > /etc/apt/sources.list.d/azure-cli.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends "azure-cli=$AZURE_CLI_PACKAGE_VERSION" \
    && az version \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/actions-runner \
    && curl --fail --location --retry 4 "https://github.com/actions/runner/releases/download/v\${RUNNER_VERSION}/actions-runner-linux-x64-\${RUNNER_VERSION}.tar.gz" -o /tmp/actions-runner.tar.gz \
    && echo "\${RUNNER_SHA256}  /tmp/actions-runner.tar.gz" | sha256sum --check \
    && tar -xzf /tmp/actions-runner.tar.gz -C /opt/actions-runner \
    && rm -f /tmp/actions-runner.tar.gz \
    && /opt/actions-runner/bin/installdependencies.sh

COPY requirements.txt /tmp/requirements.txt
RUN python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir -r /tmp/requirements.txt \
    && rm -f /tmp/requirements.txt

RUN useradd --create-home --uid 10001 runner \
    && chown -R runner:runner /opt/actions-runner /opt/venv /home/runner
COPY --chown=runner:runner entrypoint.py /opt/entrypoint.py

ENV RUNNER_HOME=/opt/actions-runner HOME=/home/runner PYTHONUNBUFFERED=1
USER 10001:10001
WORKDIR /opt/actions-runner
ENTRYPOINT ["/opt/venv/bin/python", "/opt/entrypoint.py"]
