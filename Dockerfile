FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app
EXPOSE 8080
ENV ASPNETCORE_HTTP_PORTS=8080
USER $APP_UID

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["A3DET_CODE.csproj", "./"]
RUN dotnet restore "A3DET_CODE.csproj"
COPY . .
RUN dotnet publish "A3DET_CODE.csproj" --configuration Release --no-restore --output /app/publish /p:UseAppHost=false

FROM runtime AS final
WORKDIR /app
COPY --from=build --chown=$APP_UID:$APP_UID /app/publish .
ENTRYPOINT ["sh", "-c", "exec dotnet A3DET_CODE.dll --urls http://0.0.0.0:${PORT:-8080}"]
