FROM mcr.microsoft.com/dotnet/sdk:11.0 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /repo
COPY src/ src/
COPY 35MSSharedLib1024.snk ./
RUN dotnet build src/Microsoft.Extensions.Caching.Postgres.csproj -c $BUILD_CONFIGURATION
RUN dotnet pack src/Microsoft.Extensions.Caching.Postgres.csproj -c $BUILD_CONFIGURATION --no-build --no-restore -o /packages

FROM scratch AS packages
COPY --from=build /packages/ /