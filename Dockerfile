FROM --platform=linux/x86_64 mcr.microsoft.com/dotnet/sdk:8.0.415

ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN apt update && apt install -y \
curl \
wget \
git \
build-essential \
unzip \
&& rm -rf /var/lib/apt/lists/*

RUN adduser --disabled-password --gecos 'dog' nonroot


RUN cat <<'INLINE_SCRIPT' > /root/setup_repo.sh
#!/bin/bash
set -euxo pipefail
git clone -o origin https://github.com/AzureAD/microsoft-authentication-library-for-dotnet /testbed
chmod -R 777 /testbed
cd /testbed
git reset --hard d6f9310e2f1073ad2db8ca3bf39827b9bcf26e06
git remote remove origin
dotnet restore tests/Microsoft.Identity.Test.Unit/Microsoft.Identity.Test.Unit.csproj -p:EnableWindowsTargeting=true
INLINE_SCRIPT
RUN chmod +x /root/setup_repo.sh
RUN /bin/bash /root/setup_repo.sh

WORKDIR /testbed/