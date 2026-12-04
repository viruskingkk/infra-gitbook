# 無外網建置：Azure Artifacts、Nexus、Harbor、NuGet、Maven 與 npm

> 公開教學與隔離 Lab。實際版本、授權、網路、憑證與正式環境權限須先確認；下列並非特定客戶實際部署紀錄。

## 1. 名詞
Air-gapped 是隔離網路；Upstream source 是上游套件來源；Transitive dependency 是遞移相依套件；Lockfile 是固定依賴版本及相關資訊的檔案；OCI（Open Container Initiative）規範容器產物格式。Azure Artifacts 的 package feed 與 Pipeline build artifact 是不同用途。Harbor 管理 OCI/container artifacts，不是所有 package manager 的原生 registry。

```mermaid
flowchart LR
 C["Connected acquisition zone"] --> Q["Approval / scan / checksum"]
 Q --> I["Approved offline import"]
 I --> F["Internal NuGet / Maven / npm feed"]
 I --> H["Harbor OCI"]
 F --> B["Isolated build agent"]
 H --> B
 B --> A["Artifact / SBOM / audit"]
```

## 2. 建置離線供應鏈
1. 確定 SDK/Runtime/JDK/Node、OS packages、build plugins、task extensions、base images、掃描 DB 及 CA。
2. 在核准連線區依 lockfile/版本清單下載完整遞移依賴，掃描授權與漏洞、保存來源、SHA256、核准人。
3. 依客戶流程離線匯入內部 Azure Artifacts / Nexus repository 或 Harbor；Azure DevOps Services feed 仍需服務連通，完全隔離則選內網 Server 支援的 feed 或 Nexus 等。
4. Agent 只設定內部 package source；在乾淨 cache、外網封閉的 Lab 重跑。不可因 warm cache 成功就宣稱可離線。
5. 更新掃描 DB、工具及套件需重複核准與可追溯流程。上游快取不是完整鏡像，未預先取得的套件可能失敗。

## 3. .NET NuGet
在測試專案配置 NuGet.config，使用已核准內網 feed；帳密由安全工具／credential provider 注入，不進 Git。
```xml
<configuration>
  <packageSources>
    <clear />
    <add key="internal" value="https://nuget.lab.example/v3/index.json" />
  </packageSources>
</configuration>
```

```bash
# 前提：已存在有效 packages.lock.json 及專案
dotnet restore --configfile NuGet.config --locked-mode
dotnet build --no-restore --configuration Release
dotnet test --no-build --no-restore --configuration Release
dotnet publish --no-build --no-restore --configuration Release -o out
```

若專案包含不同 runtime 或 framework，publish 需用對應 restore/build 參數。ASP.NET Framework 可能需 Windows MSBuild 與特定 reference assemblies，不應硬套 dotnet CLI。

## 4. Maven Java
```xml
<settings>
  <mirrors>
    <mirror>
      <id>internal</id><mirrorOf>*</mirrorOf>
      <url>https://maven.lab.example/repository/maven-public/</url>
    </mirror>
  </mirrors>
</settings>
```

```bash
mvn -s settings.xml -B clean verify
# 完全禁止連線時，只有本地 repository 已完整才可：
mvn -o -s settings.xml -B verify
```

內部 repository 可達的封閉網路不需要強制 -o；-o 會連內部 repository 都不存取。plugins、parent POM、extensions、test tool 亦需備齊。

## 5. Node.js / npm
```text
registry=https://npm.lab.example/repository/npm-group/
strict-ssl=true
```

```bash
npm ci
npm test
npm run build
```

檢查 package-lock 的 resolved URL、安裝腳本可能外連、原生編譯器與 OS ABI。不能把 npm ci --offline 當作內部 registry 模式，除非 cache 完整且測試過。

## 6. Harbor
以核准來源取得固定 digest 的 image，掃描、驗證、匯入內網 registry，設定 robot account 最小權限、TLS、retention、tag immutability（依支援）。若完全隔離，掃描 DB 也需離線更新。避免 docker login 密碼在命令列；使用受控 credential store。

## 7. 故障
NU1301 查 feed service index、CA、身份；Maven resolution 查 mirror/group、POM、plugin；npm 404 查 package scope、resolved URL 與 feed；缺 runtime 查工具鏈。所有驗收須在乾淨 Agent cache 和核准網路限制下完成。官方：[Azure Artifacts upstream](https://learn.microsoft.com/en-us/azure/devops/artifacts/how-to/set-up-upstream-sources)、[NuGet config](https://learn.microsoft.com/en-us/nuget/reference/nuget-config-file)、[Maven settings](https://maven.apache.org/settings.html)、[npm ci](https://docs.npmjs.com/cli/commands/npm-ci/)。
