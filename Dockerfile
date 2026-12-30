# Hard code to known good version of softfp
FROM vitasdk/vitasdk-softfp:nightly-20261225.2
# Bug in 16 byte alignment in OpenAL needs to be patched
COPY extras/scripts/build_openal.sh /tmp/
RUN sh /tmp/build_openal.sh
RUN git config --system --add safe.directory '*'
WORKDIR /vita-dev/bgda-vita