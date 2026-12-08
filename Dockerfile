# ---- Derleme aşaması ----
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY MiniHIDS.Core/MiniHIDS.Core.csproj MiniHIDS.Core/
COPY MiniHIDS/MiniHIDS.csproj MiniHIDS/
RUN dotnet restore MiniHIDS/MiniHIDS.csproj
COPY MiniHIDS.Core/ MiniHIDS.Core/
COPY MiniHIDS/ MiniHIDS/
RUN dotnet publish MiniHIDS/MiniHIDS.csproj -c Release -o /app/publish /p:UseAppHost=false

# ---- Çalışma aşaması (hedef sunucu + HIDS) ----
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-server nginx rsyslog procps curl \
 && rm -rf /var/lib/apt/lists/*

# Test kullanıcısı ve auth.log'u dosyaya yazan sade rsyslog ayarı
RUN useradd -m -s /bin/bash testuser && echo "testuser:Test1234" | chpasswd
RUN printf 'module(load="imuxsock")\nauth,authpriv.* action(type="omfile" file="/var/log/auth.log" template="RSYSLOG_FileFormat")\n' > /etc/rsyslog.conf

ENV ASPNETCORE_URLS=http://+:8080
WORKDIR /app
COPY --from=build /app/publish .
COPY MiniHIDS/entrypoint.sh /entrypoint.sh
RUN sed -i 's/\r$//' /entrypoint.sh && chmod +x /entrypoint.sh

EXPOSE 22 80 8080
ENTRYPOINT ["/entrypoint.sh"]