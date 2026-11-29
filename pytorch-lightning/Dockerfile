FROM python:3.11

WORKDIR /app

COPY codebase /app/pytorch-lightning

# codebase/pyproject.toml's [build-system] pins setuptools unbounded, with
# no build-backend specified - pip falls back to a legacy setup.py build,
# whose internals need pkg_resources. pip's isolated build env installs
# whatever setuptools is latest at build time; once that crosses the
# version that dropped pkg_resources, the legacy build crashes with
# "ModuleNotFoundError: No module named 'pkg_resources'". Pre-installing a
# pinned setuptools<81 (last version retaining pkg_resources) into the main
# env doesn't help - pip's PEP517 build isolation ignores it and fetches
# its own copy - so pin it via PIP_CONSTRAINT instead, which pip does apply
# to isolated build environments.
RUN echo "setuptools<81" > /tmp/build_constraints.txt
RUN PIP_CONSTRAINT=/tmp/build_constraints.txt pip install --no-cache-dir -e "/app/pytorch-lightning[extra]"

# setup.py deliberately WIDENS pinned upper bounds in requirements/app/app.txt
# (e.g. "uvicorn<0.24.0" -> effectively unbounded) unless
# FREEZE_REQUIREMENTS=1 is set - see _setup_args() in src/lightning/__setup__.py,
# which calls load_requirements(unfreeze="major") by default. Without this,
# pip installs uvicorn==0.54.0+, which removed the private
# `setup_event_loop` method this old pytorch-lightning version's
# core/api.py calls directly, crashing on startup. Setting
# FREEZE_REQUIREMENTS=1 for the whole install (tried first) is too blunt -
# it also freezes lightning[extra]'s own internal "lightning-utilities<0.10.0"
# pin against lightning-fabric's "lightning-utilities>=0.10.0", a real
# pre-existing conflict between this release's own sub-packages that the
# normal unfrozen install silently papers over. Override just uvicorn
# post-install instead, leaving the rest of the install unfrozen. Same
# loosening also strips requirements/app/app.txt's "fastapi>=0.92.0,<0.104.0"
# bound, installing fastapi==0.165.0; since "starlette" has no bound of its
# own (left to fastapi's own pin, per the inline comment), it drifts to
# whatever fastapi's loosened range allows too, and the combination crashes
# Jinja2 template rendering ("unhashable type: 'dict'" inside Starlette's
# TemplateResponse). Re-pinning fastapi to its real upper bound pulls a
# compatible starlette back in transitively - one fix for both.
RUN pip install --no-cache-dir 'uvicorn<0.24.0' 'fastapi>=0.92.0,<0.104.0'

# setup.py's _setup_args() (src/lightning/__setup__.py) is supposed to
# download the prebuilt UI bundle (_download_frontend, in .actions/
# assistant.py) as a side effect of running setup.py - but `pip install -e`
# only runs the PEP517 editable-build metadata hooks, not a full legacy
# `setup.py install`, so this side effect never fires. Without it,
# src/lightning/app/ui/index.html is missing and the app crashes on
# startup (FileNotFoundError) the moment it tries to serve its dashboard.
# Confirmed the download function itself works fine when called directly -
# just invoke it explicitly instead of relying on the broken side effect.
# _download_frontend silently swallows any failure (prints a message,
# doesn't raise) so a transient network blip doesn't fail this RUN step -
# it just leaves the UI dir missing, and Docker then caches that "success"
# layer. Verify the directory actually exists afterward and retry a few
# times if not, so a real failure fails the build loudly instead of
# silently producing a broken image.
RUN for i in 1 2 3; do \
      python3 -c "import sys; sys.path.insert(0, '/app/pytorch-lightning/.actions'); import assistant; assistant._download_frontend('/app/pytorch-lightning/src/lightning/app', version='v0.0.0')"; \
      [ -f /app/pytorch-lightning/src/lightning/app/ui/index.html ] && break; \
      echo "UI download attempt $i failed, retrying..."; sleep 5; \
    done; \
    [ -f /app/pytorch-lightning/src/lightning/app/ui/index.html ]

COPY app.py /app/app.py

ENV LIGHTNING_APP_STATE_URL=http://0.0.0.0

CMD ["python3", "-m", "lightning", "run", "app", "app.py"]
