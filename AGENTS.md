電気工事士育成RPG - AGENTS.md
プロジェクト概要

本プロジェクトは Flutter 製の

「電気工事士育成RPG」

を開発する。

目的はクイズアプリではなく、

現場を周回 ↓ 経験値獲得 ↓ レベルアップ ↓ 工具購入 ↓ 上位現場解放

を繰り返す RPG を作ること。

ドラクエ方式を採用する。

言語ルール
日本語で回答する
日本語で説明する
日本語で提案する
出力ルール

差分修正禁止

部分修正禁止

必ずファイル全文を出力すること

Ctrl+A Delete 貼り付け

で置換可能な状態にすること

会話履歴依存禁止

以下の表現は禁止

先ほど
前回
以前のコード
上記コード
過去の実装
既存の内容

必要な情報は AGENTS.md に明記すること。

────────────────────────

ここまで貼り付けて保存してください。

保存後に

PowerShell
type AGENTS.md

を実行して結果を見せてください。

正しく貼り付けられたことを確認したら、第2ブロック（PlayerModel、StageModel、MissionModel）を続けます。

長いAGENTS.mdを一度にやると VS Code やブラウザ側が勝手にMarkdown化することがあるので、安全に分割して進めましょう。
プレイヤー設計
PlayerModel

保持項目

money

exp

level

tools

licenses

clearedMissions

rewardedMissions

レベルシステム

レベル計算式

level = exp ~/ 100 + 1

例

0 EXP → Lv1

100 EXP → Lv2

200 EXP → Lv3

300 EXP → Lv4

500 EXP → Lv6

1000 EXP → Lv11

Tool購入ルール

購入成功時は

所持金を減算
Toolを追加
Save実行
notifyListeners実行

を行う

Mission成功ルール

Mission成功時は

rewardMoney付与
rewardExp付与
Save実行
レベル再計算

を行う

StageModel

保持項目

id

name

reward

exp

requiredLevel

requiredTool

StageModel

class StageModel {

final String id;

final String name;

final int reward;

final int exp;

final int requiredLevel;

final String? requiredTool;

}

MissionModel

保持項目

id

stageId

type

title

question

choices

answer

rewardMoney

rewardExp

measurementValues

dragTargets

MissionModel

class MissionModel {

final String id;

final String stageId;

final MissionType type;

final String title;

final String question;

final List choices;

final String answer;

final int rewardMoney;

final int rewardExp;

final Map<String, String>? measurementValues;

final List? dragTargets;

}
Stage と Mission の紐付け

Mission と Stage は id で紐付ける

禁止

missions[index]

使用する方式

missions.where( (m) => m.stageId == stage.id, )

ランダム出題

dart:math を使用する

使用例

final mission = matchingMissions[ Random().nextInt( matchingMissions.length, ) ];

現場解放条件

現場解放は

requiredLevel

AND

requiredTool

で判定する

例

Lv5

絶縁抵抗計

↓

漏電調査解放

案件ID一覧

lighting

照明交換

outlet

コンセント交換

leakage

漏電調査

aircon_circuit

エアコン専用回路施工

aircon_install

エアコン設置

panel

分電盤交換

ground

接地工事

motor

三相モータ取付

thermal

工場異常発熱調査

high_voltage

高圧受電設備点検

Mission構成

1案件につき5問

例

lighting_001

lighting_002

lighting_003

lighting_004

lighting_005

すべて

stageId = lighting

で管理する
現在実装済み
モデル
PlayerModel
StageModel
MissionModel
ToolModel
Provider
PlayerProvider
Repository
StageRepository
MissionRepository
ToolRepository
Service
SaveService
画面
Home
ToolShopPage
StagePage
MissionPage
RewardPage
PuzzlePage
LeakagePage
実装済み機能
Tool購入
所持金管理
EXP管理
レベル計算
Save
Load
Stage解放
requiredLevel
requiredTool
Stage-Mission id紐付け
ランダム出題
進行中
MissionRepository

現在

4案件

lighting
outlet
leakage
aircon_circuit

実装中

ランダム出題

実装済み

今後拡張予定

今後実装予定
Mission拡張

4案件 × 5問

↓

20問

案件拡張

10案件 × 5問

↓

50問以上

レベル解放

Lv

↓

案件解放

Tool解放

Tool

↓

案件解放

ライセンス機能

第二種電気工事士

第一種電気工事士

消防設備士

など

パズル化

照明交換

↓

配線パズル

コンセント交換

↓

結線パズル

漏電調査

↓

回路切り分けパズル

エアコン工事

↓

専用回路パズル

Agent実装ルール

コード生成前に

必ず

Model
Provider
Repository
Service

との整合性を確認すること

変更対象ファイル一覧を提示すること

存在確認していない

クラス
プロパティ
メソッド

を参照しないこと

品質管理

flutter analyze

が通ること

コンパイル可能な状態を維持すること

エラーゼロを優先すること

絶対禁止

差分修正

部分修正

推測実装

会話履歴依存

missions[index]

存在しないプロパティ参照

存在しないメソッド呼び出し

「ここだけ変更してください」

という回答

必ずファイル全文で出力すること