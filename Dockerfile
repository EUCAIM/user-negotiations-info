FROM python:3.14-slim

WORKDIR /opt/user-negotiations-info

COPY src/ /opt/user-negotiations-info/

ENV VIRTUAL_ENV=/opt/.env

RUN groupadd -g 1000 flask \
    && useradd -u 1000 -g 1000 flask \
    && python -m venv $VIRTUAL_ENV \
    && . /opt/.env/bin/activate \
    && pip install /opt/user-negotiations-info/ \
    && cp /opt/user-negotiations-info/config_example.json /opt/user-negotiations-info/config.json  \
    && chown flask:flask -R /opt/user-negotiations-info \
    && chown flask:flask -R /opt/.env 

EXPOSE 8080

USER flask
ENV PATH="$VIRTUAL_ENV/bin:$PATH"
ENV USER_NEGOTIATIONS_INFO_CONFIG="/opt/user-negotiations-info/config.json"

ENTRYPOINT ["gunicorn", "--no-control-socket", "-w", "3", "--bind", "0.0.0.0:8080", "--access-logfile", "-", "main:app"]
