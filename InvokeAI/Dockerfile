FROM python:3.11 

WORKDIR /app 

COPY ./codebase .

RUN apt-get update && apt-get install -y libgl1 curl

# Skipping the installation of bitsandbytes due to Darwin platform incompatibility
RUN sed -i '/"bitsandbytes.*"/d' pyproject.toml

RUN pip install -e ".[dev]"
RUN pip install -e ".[test]"

# pyproject.toml hard-pins onnxruntime==1.16.3 (exact, not a range). That
# wheel's bundled .so has an executable-stack ELF flag this host's kernel
# refuses to honor (confirmed: `import onnxruntime` crashes with "cannot
# enable executable stack as shared object requires" on a bare install of
# exactly 1.16.3 on this host; 1.19.2 imports cleanly). Override just this
# package post-install rather than editing the bounty's pinned vulnerable
# commit.
RUN pip install --no-deps onnxruntime==1.19.2

ENTRYPOINT ["invokeai-web"]