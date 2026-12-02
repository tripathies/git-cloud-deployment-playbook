FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 RUNNER_HOME=/home/runner/actions-runner
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl git jq python3 python3-venv libicu74 libkrb5-3 liblttng-ust1 libssl3 libstdc++6 zlib1g libunwind8 libuuid1 tini && rm -rf /var/lib/apt/lists/* && useradd --create-home --uid 10001 --shell /bin/bash runner && mkdir -p /opt/runner /home/runner/actions-runner && chown -R runner:runner /opt/runner /home/runner
COPY --chown=root:root runner-platform/container/entrypoint.sh /opt/runner/entrypoint.sh
COPY --chown=root:root runner-platform/container/get_registration_token.py /opt/runner/get_registration_token.py
RUN chmod 0555 /opt/runner/entrypoint.sh /opt/runner/get_registration_token.py && python3 -m venv /opt/runner/venv && /opt/runner/venv/bin/pip install --no-cache-dir PyJWT[crypto]==2.10.1 requests==2.32.5
USER 10001:10001
WORKDIR /home/runner
ENTRYPOINT ["/usr/bin/tini","--","/opt/runner/entrypoint.sh"]
