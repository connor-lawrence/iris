FROM ubuntu:26.04
ENV HISTFILE=/dev/null
RUN apt-get update && apt-get install -y --no-install-recommends git gcc make binutils gnu-efi
WORKDIR /home/iris
CMD ["bash"]
