FROM mcr.microsoft.com/mssql/server:2022-latest

LABEL maintainer="database-lab"
LABEL database="mssql"

USER root
COPY init/ /init/
COPY entrypoint.sh /entrypoint.sh
# strip Windows CRLF line endings so the script runs on Linux
RUN sed -i 's/\r$//' /entrypoint.sh && chmod +x /entrypoint.sh && chmod -R a+rX /init
USER mssql

EXPOSE 1433
ENTRYPOINT ["/entrypoint.sh"]
