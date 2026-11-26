FROM ubuntu:26.04
ENV HISTFILE=/dev/null
RUN apt-get update && apt-get install -y git gcc make binutils gnu-efi ovmf
WORKDIR /home/iris
CMD ["bash"]
