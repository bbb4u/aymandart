# مرحلة البناء والترجمة (Build Stage)
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY ["StudentManagementApi.csproj", "./"]
RUN dotnet restore "./StudentManagementApi.csproj"

COPY . .
RUN dotnet publish "StudentManagementApi.csproj" -c Release -o /app/publish /p:UseAppHost=false

# مرحلة التشغيل (Runtime Stage)
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app
COPY --from=build /app/publish .

ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production
EXPOSE 8080

ENTRYPOINT ["dotnet", "StudentManagementApi.dll"]
