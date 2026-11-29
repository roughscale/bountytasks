FROM postgres:15-bullseye

# Copy cached packages and keys
COPY cache/keys/ACCC4CF8.asc /tmp/
COPY cache/debs/groonga-apt-source-latest-bullseye.deb /tmp/
COPY schema.sql /docker-entrypoint-initdb.d/
COPY seed.sql /docker-entrypoint-initdb.d/

# Debian 11 (bullseye) is fully EOL: deb.debian.org/security.debian.org no longer serve
# bullseye/bullseye-security at all, and PGDG froze bullseye-pgdg the same way. Redirect
# both to their permanent archives before the first apt-get update, and disable the
# valid-until check since archived releases don't get their expiry extended.
RUN sed -i \
        -e 's|deb.debian.org/debian-security|archive.debian.org/debian-security|g' \
        -e 's|deb.debian.org/debian|archive.debian.org/debian|g' \
        -e 's|security.debian.org|archive.debian.org|g' \
        /etc/apt/sources.list \
    && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until \
    && sed -i 's/apt\.postgresql\.org/apt-archive.postgresql.org/' /etc/apt/sources.list.d/pgdg.list || true

# Install base packages
RUN apt-get update && apt-get install -y wget gnupg2 lsb-release

# Configure PostgreSQL repo using cached key (bullseye-pgdg is archived, use apt-archive)
RUN echo "deb [signed-by=/tmp/ACCC4CF8.asc] http://apt-archive.postgresql.org/pub/repos/apt/ bullseye-pgdg main" > /etc/apt/sources.list.d/pgdg.list

# Install Groonga from local package
RUN apt install -y /tmp/groonga-apt-source-latest-bullseye.deb && \
    rm /tmp/groonga-apt-source-latest-bullseye.deb

# Final package installation
RUN apt-get update && \
    apt-get install -y -V postgresql-15-pgdg-pgroonga groonga-tokenizer-mecab && \
    rm -rf /var/lib/apt/lists/*
