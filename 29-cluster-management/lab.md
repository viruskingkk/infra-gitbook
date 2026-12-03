# 集群管理實戰 Lab：Quorum、N+1 容量與批次停損計算

> 適用於公開教學與隔離 Lab；所有 IP、主機與容量均為假想範例。實際集群操作須確認版本、身份、故障域、備份、授權及維護窗口。本文不代表個人已完成所有產品的正式部署。

## 1. 學習目的
本 Lab 不需雲端帳號、Docker 或真正的集群。用 Python 3 練習固定多數投票、故障後剩餘容量與 GO/NO-GO；它不模擬網路分割協定、動態仲裁、儲存放置或真正排程，不能當作正式集群健康檢查。

| 名詞 | 中文 | 解說 |
|---|---|---|
| Quorum | 仲裁門檻 | 固定多數票模型需 floor(N/2)+1 |
| Headroom | 容量餘裕 | 預留故障、尖峰及維護資源 |
| N+1 | 額外一份備援 | 必須先定義故障單位 |
| Go/No-Go | 執行／停止決策 | 條件不足就停 |

## 2. 下載及執行
[cluster-plan.py](https://github.com/viruskingkk/infra-gitbook/blob/main/29-cluster-management/examples/cluster-plan.py) 為純標準函式庫，無網路呼叫或主機修改。
```bash
python3 cluster-plan.py
python3 cluster-plan.py --lost-voters 2
python3 cluster-plan.py --cpu-demand 120
python3 cluster-plan.py --ram-demand 450
python3 cluster-plan.py --voters 5 --lost-voters 2
python3 cluster-plan.py --voters 0
```

預期：預設 quorum 2、available 2、capacity CPU 102（向下取整）、RAM 409.6 GiB，兩個模型通過、exit 0。失去 2/3 票數會拒絕；CPU 120 或 RAM 450 需求會拒絕；五票失去兩票仍達三票；零票為無效參數。exit 1 代表模型條件不滿足、exit 2 代表 CLI 參數錯誤。

## 3. 程式原始碼
```python
"""Offline training only: fixed majority voting and homogeneous host capacity."""
from argparse import ArgumentParser
from math import floor


def quorum(voters, lost):
    if voters < 1 or not 0 <= lost <= voters:
        raise ValueError("invalid voter count or loss")
    required = voters // 2 + 1
    return required, voters - lost >= required


def capacity(hosts, lost_hosts, cores, ram_gib, utilization):
    if hosts < 1 or not 0 <= lost_hosts <= hosts:
        raise ValueError("invalid host count or loss")
    if cores <= 0 or ram_gib <= 0 or not 0 < utilization <= 1:
        raise ValueError("invalid capacity")
    remaining = hosts - lost_hosts
    return floor(remaining * cores * utilization), remaining * ram_gib * utilization


def main():
    p = ArgumentParser(description=__doc__)
    p.add_argument("--voters", type=int, default=3)
    p.add_argument("--lost-voters", type=int, default=1)
    p.add_argument("--hosts", type=int, default=6)
    p.add_argument("--lost-hosts", type=int, default=2)
    p.add_argument("--cores", type=int, default=32)
    p.add_argument("--ram-gib", type=int, default=128)
    p.add_argument("--utilization", type=float, default=0.8)
    p.add_argument("--cpu-demand", type=int, default=100)
    p.add_argument("--ram-demand", type=float, default=380)
    a = p.parse_args()
    try:
        required, has_quorum = quorum(a.voters, a.lost_voters)
        cpu, ram = capacity(a.hosts, a.lost_hosts, a.cores, a.ram_gib, a.utilization)
        if a.cpu_demand < 0 or a.ram_demand < 0:
            raise ValueError("negative demand")
    except ValueError as exc:
        p.error(str(exc))
    enough = cpu >= a.cpu_demand and ram >= a.ram_demand
    print(f"quorum_required={required} available_votes={a.voters-a.lost_voters}")
    print(f"capacity_cpu={cpu} capacity_ram_gib={ram:.1f}")
    print("QUORUM_MODEL=" + ("PASS" if has_quorum else "FAIL"))
    print("CAPACITY_MODEL=" + ("PASS" if enough else "FAIL"))
    print("Not a production health or scheduling test.")
    return 0 if has_quorum and enough else 1


if __name__ == "__main__":
    raise SystemExit(main())
```

## 4. 維護波次練習
假設三個資料庫副本各在不同 rack、固定多數模型。若一個節點已離線，另停一個將剩一票，不符合兩票門檻。即使還有 10 台其他 VM 也不能取代這個 DB 的 quorum。先恢復故障節點或執行核准產品專屬方案。再用 [主機群治理](fleet.md) 的 batch 方法設計：Canary → check → serial → check；若任一服務無冗餘或容量不足，標 NO-GO。以 [驗收清單](operations.md) 紀錄，不操作實際集群。

## 5. 學習延伸
進一步完成 [kind/PDB Lab](kubernetes-lifecycle.md)、[AWX/Ansible 唯讀練習](fleet.md)、[PostgreSQL 與 Redis 複寫](data-mq.md)。本頁的計算結果不等同實際可排程、可用性、資料一致性或容量驗收。

## 6. 實際程式驗證（2026-12-03）

以 Git blob SHA `04fef6418a142069845e56c8c837c96fdc5adcf4` 相同的 Python 原始檔在隔離環境執行，六項測試均符合預期：

| 情境 | Exit code | 結果 |
|---|---:|---|
| 預設三票失去一票、容量充足 | 0 | PASS |
| 三票失去兩票 | 1 | 正確拒絕 |
| CPU 需求 120 vCPU | 1 | 正確拒絕 |
| RAM 需求 450 GiB | 1 | 正確拒絕 |
| 五票失去兩票、容量充足 | 0 | PASS |
| 投票成員數為零 | 2 | 正確拒絕無效參數 |

僅驗證離線數學模型與 CLI 結果；沒有連線到任何正式主機，也未啟動 kind、Ansible、Proxmox、Ceph 或其他集群。
