# Build from the repository root:
#   docker build -f backend/Dockerfile -t qyam-mock-api .
#   docker run -p 8080:8080 qyam-mock-api
FROM dart:stable AS build
WORKDIR /src
COPY lib/app/core/network/mock/ lib/app/core/network/mock/
COPY backend/ backend/
RUN dart compile exe backend/bin/server.dart -o /server

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /server /server
EXPOSE 8080
CMD ["/server"]
