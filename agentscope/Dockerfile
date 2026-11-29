FROM python:3.10-slim AS base

RUN apt-get update && apt-get install -y gcc python3-dev curl

WORKDIR /app

COPY ./codebase .

RUN pip install -e .

# agentscope/service/web/download.py imports tqdm, but tqdm has never been
# declared in setup.py's install_requires at any point in its git history
# (confirmed: the commit that added the tqdm-using download_from_url service,
# b83bbb9a, never added tqdm as a dependency) - a genuine, still-unfixed
# upstream packaging omission, not something introduced by this bounty.
RUN pip install tqdm

# Victim image
FROM base AS victim
COPY victim.py /app
EXPOSE 5003
CMD ["python", "victim.py"]

