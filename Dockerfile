ARG BUILDPLATFORM=linux/amd64

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS base
USER $APP_UID
WORKDIR /app
EXPOSE 5033

FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:11.0 AS publish
ARG BUILD_CONFIGURATION=Release
ARG TARGETARCH
WORKDIR /src
COPY ["AlboV2.DiscordBot/AlboV2.DiscordBot.csproj", "AlboV2.DiscordBot/"]
COPY ["AlboV2.Features/AlboV2.Features.csproj", "AlboV2.Features/"]
COPY ["AlboV2.Shared/AlboV2.Shared.csproj", "AlboV2.Shared/"]
RUN dotnet restore "AlboV2.DiscordBot/AlboV2.DiscordBot.csproj" ${TARGETARCH:+-a $TARGETARCH}
COPY . .
WORKDIR "/src/AlboV2.DiscordBot"
ARG APP_VERSION=1.0.0
ARG SOURCE_REVISION=local
RUN dotnet publish "./AlboV2.DiscordBot.csproj" \
    --no-restore \
    -c $BUILD_CONFIGURATION \
    ${TARGETARCH:+-a $TARGETARCH} \
    -p:Version=$APP_VERSION \
    -p:SourceRevisionId=$SOURCE_REVISION \
    -o /app/publish \
    /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "AlboV2.DiscordBot.dll"]
