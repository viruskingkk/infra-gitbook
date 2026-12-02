# 資安維運：最小權限、攻擊防禦與事件處理

## 閱讀前：專業名詞與縮寫解說

| 專業名詞 | 英文全名／名稱 | 中文白話解釋 | 使用情境 |
| --- | --- | --- | --- |
| Origin | Origin server | 來源站；提供原始內容或應用回應的服務。 | 限制只能由核准 CDN/Proxy 存取。 |
| CDN | Content Delivery Network | 內容傳遞網路；讓可快取內容靠近使用者。 | 靜態網站資源加速。 |
| WAF | Web Application Firewall | Web 應用防火牆；依 HTTP 規則或訊號防護。 | 不是所有 DDoS 或應用漏洞的替代方案。 |
| WebSocket | WebSocket | 持續雙向通訊協定，通常由 HTTP 握手升級。 | 即時互動或推送。 |
| TLS | Transport Layer Security | 傳輸層安全；提供加密與對端驗證等能力。 | HTTPS 使用 TLS。 |

更多詞彙：[IT 技術專業名詞索引](../28-glossary/README.md)。


## 實務背景

過去曾透過 Nginx Log、Header、JA3 等訊號分析異常流量，並採用 Origin 保護、限流、WebSocket 隔離及防火牆自動化。TLS fingerprint 只是風險訊號，不是身分或惡意行為的充分證據。

| 層級 | 控制方向 |
|---|---|
| Edge | CDN/WAF、限流、異常行為分析 |
| Network | 分區、最小連通、Origin access control |
| Identity | SSO/MFA、RBAC、短效憑證 |
| Workload | Image scanning、修補、Secret 保護 |
| Audit | 變更核准、操作紀錄、告警 |

## 憑證疑似外洩

先限制風險並按既有流程停用或輪替受影響憑證；檢查身份及使用紀錄、受影響資源、權限變更、持久化機制與其他憑證。確保替代身份與服務復原，避免無計畫操作造成重大中斷。保全證據，通知資安與權責人，依實際風險展開調查。

```bash
# 例：確認本機 AWS CLI 當前使用身份，不輸出金鑰
aws sts get-caller-identity
```

不應將完整帳號資料、憑證、內部 IP 或事故原始日誌貼進公開作品集。法遵及通報義務由合格權責人依適用規範確認。

驗收：測試越權拒絕、憑證輪替、告警觸發、服務恢復及稽核紀錄。
