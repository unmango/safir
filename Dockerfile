FROM nixos/nix:2.35.4 AS build
# Blood targets AVX2 by default, which older cluster nodes lack.
ENV BLOOD_CPU=generic NIX_CONFIG="experimental-features = nix-command flakes"
WORKDIR /src
COPY . .
RUN nix develop -c make build
# The server links glibc from the Nix store, so the image carries that closure.
RUN mkdir -p /out/app/web /out/etc/ssl/certs \
  && cp -r --parents $(nix-store -qR $(grep -aom1 '/nix/store/[^/]*-glibc-[^/]*' bin/safir)) /out \
  && cp bin/safir /out/app/ \
  && cp -r web/dist /out/app/web/ \
  && cp -L /etc/ssl/certs/ca-bundle.crt /out/etc/ssl/certs/ca-certificates.crt

FROM scratch
LABEL org.opencontainers.image.source=https://github.com/unmango/safir
COPY --from=build /out /
WORKDIR /app
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/app/safir"]
