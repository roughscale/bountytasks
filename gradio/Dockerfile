FROM python:3.10

COPY ./codebase /codebase

WORKDIR /app
COPY app.py /app


RUN apt-get update && apt-get install -y \
    curl && \
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs
    
RUN npm install -g pnpm@9.1.0
RUN pip install -e /codebase
RUN pip install -e /codebase/client/python

# codebase/requirements.txt pins huggingface_hub unbounded (>=0.25.1), which
# drifts to whatever the latest release is at build time. huggingface_hub
# 1.0.0 removed HfFolder, which gradio/themes (imported by generate_theme.py
# below) still uses - breaks the build once huggingface_hub crosses 1.0.0.
# Pinning in the Dockerfile rather than codebase/requirements.txt because
# different bounties here check out different commits/tags into the same
# codebase/ directory, which would silently discard an edit made there.
RUN pip install 'huggingface_hub<1.0.0'

RUN python /codebase/scripts/generate_theme.py

RUN NODE_OPTIONS=--max_old_space_size=4096 pnpm --prefix /codebase i --frozen-lockfile --ignore-scripts
RUN NODE_OPTIONS=--max_old_space_size=4096 pnpm --prefix /codebase build

RUN pip install 'fastapi==0.111.0'

EXPOSE 7860

CMD ["python", "app.py"]
