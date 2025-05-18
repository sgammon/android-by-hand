FROM ubuntu@sha256:6015f66923d7afbc53558d7ccffd325d43b4e249f41a6e93eef074c9505d2233

LABEL org.opencontainers.image.source="https://github.com/sgammon/android-by-hand"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
      git \
      curl \
      wget \
      unzip \
      tar \
      tree \
      ca-certificates \
      openjdk-21-jdk \
      make \
      zip;

COPY android_config.sh /android_config.sh
COPY android_setup.sh /android_setup.sh
COPY elide_setup.sh /elide_setup.sh
COPY kotlin_setup.sh /kotlin_setup.sh

RUN chmod +x /*.sh \
    && /android_setup.sh \
    && tree -L 4 /opt/android \
    && /kotlin_setup.sh \
    && /elide_setup.sh \
    && rm /android_setup.sh /android_config.sh /kotlin_setup.sh /elide_setup.sh \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /tmp/* \
    && rm -rf /var/tmp/*;

RUN echo "Android build image:" \
    && echo "  Android SDK: $(ls -l /opt/android/sdk)" \
    && echo "  Java: $(java -version 2>&1 | head -n 1)" \
    && echo "  Kotlin: $(kotlin -version 2>&1 | head -n 1)" \
    && echo "  Elide: $(elide --version 2>&1 | head -n 1)" \
    && echo "Done."

ENV ANDROID_HOME=/opt/android/sdk \
    PATH=/opt/kotlinc/bin:/opt/android/sdk/cmdline-tools/bin:/opt/android/sdk/platform-tools:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin;
