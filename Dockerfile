FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Kolkata
ARG NGROK_AUTHTOKEN="37W6luKTN7jw3iwrbJ1dD2iTTpM_3EGmso5W77xZVx1fc8dGR"
ARG ROOT_PASSWORD="Darkboy336"

RUN apt-get update && \
    apt-get install -y --no-install-recommends apt-utils ca-certificates gnupg2 curl wget lsb-release tzdata && \
    ln -fs /usr/share/zoneinfo/${TZ} /etc/localtime && \
    dpkg-reconfigure --frontend noninteractive tzdata && \
    rm -rf /var/lib/apt/lists/*

RUN apt-get update && \
    apt-get install -y --no-install-recommends openssh-server wget curl git nano sudo software-properties-common && \
    rm -rf /var/lib/apt/lists/*

RUN add-apt-repository ppa:deadsnakes/ppa -y && \
    apt-get update && \
    apt-get install -y --no-install-recommends python3.12 python3.12-venv && \
    rm -rf /var/lib/apt/lists/*

RUN update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.12 1

RUN echo "root:${ROOT_PASSWORD}" | chpasswd \
    && mkdir -p /var/run/sshd \
    && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config || true \
    && sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config || true

RUN curl -sSL https://ngrok-agent.s3.amazonaws.com/ngrok.asc | tee /etc/apt/trusted.gpg.d/ngrok.asc >/dev/null \
    && echo "deb https://ngrok-agent.s3.amazonaws.com buster main" | tee /etc/apt/sources.list.d/ngrok.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends ngrok \
    && rm -rf /var/lib/apt/lists/*

RUN if [ -n "${NGROK_AUTHTOKEN}" ]; then ngrok config add-authtoken "${NGROK_AUTHTOKEN}"; fi

RUN echo "Dark" > /etc/hostname
RUN echo 'export PS1="root@Dark:\\w# "' >> /root/.bashrc
EXPOSE 22

RUN echo '#!/bin/bash\n\
/usr/sbin/sshd\n\
echo "Starting ngrok..."\n\
ngrok tcp 8388 --log=stdout &\n\
NGROK_PID=$!\n\
sleep 10\n\
if ps -p $NGROK_PID > /dev/null; then\n\
    wait $NGROK_PID\n\
else\n\
    tail -f /dev/null\n\
fi' > /start.sh && chmod +x /start.sh

CMD ["/start.sh"]
