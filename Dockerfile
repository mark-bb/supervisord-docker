ARG         IMAGE_BASE

FROM        $IMAGE_BASE
MAINTAINER  Mark Barinstein <mark.barinstein@gmail.com>
ARG         INSTALLCMD=/setup/install.sh

COPY        cfg/ /setup/
RUN         --mount=type=bind,source=distrib,target=/tmp/distrib --mount=type=secret,id=secret $INSTALLCMD

USER        user
WORKDIR     /home/user
CMD         ["/setup/startup.sh"]
