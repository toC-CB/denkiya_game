# Future Backlog

この文書は将来の拡張候補を管理する。今回のタスクでは、以下の項目を実装しない。

## Future Task 001：見習いカテゴリ追加

### 目的

ゲーム開始直後に案件が存在しない問題を解消する。

### 現状

`JobCategory`：

- `residentialElectrical`
- `industrialElectrical`
- `highVoltageFacility`

### 将来

カテゴリを以下へ変更する。

- `beginner`
- `residentialElectrical`
- `industrialElectrical`
- `highVoltageFacility`

初期プレイヤーの`unlockedJobCategories`：

```dart
[
  JobCategory.beginner,
]
```

追加予定案件：

- 工具整理
- 材料運搬
- 安全確認
- 現場清掃

これらの案件は資格不要で受注可能とする。

## Future Task 002：QualificationRewardService作成

### 現状

`submitSecondClassElectricianExam()`内で`JobCategory.residentialElectrical`を直接解放している。

### 将来

資格報酬の管理を`QualificationRewardService`へ集約する。

```dart
QualificationReward rewardFor(
  qualificationId,
);
```

管理対象：

- 解放カテゴリ
- 解放イベント
- 解放工具
- 解放役職
- 解放称号

資格ごとのゲーム進行を一元管理する。

## Future Task 003：第一種実務経験条件

第一種電気工事士の受験条件に以下を追加する。

```dart
experienceDays >= 1095
```

条件不足時は「実務経験が不足しています」と表示する。

- 勉強は可能とする。
- 受験申込のみ制限する。

## Future Task 004：資格判定のライセンス化

### 現状

`currentQualification`で各種判定を実施している。

### 将来

ゲームロジックの判定に`licenses`を利用し、`currentQualification`は表示専用へ変更する。

```dart
licenses.contains(
  PlayerModel.secondClassElectrician,
)
```

複数資格の保有を前提とした設計へ移行する。

## Future Task 005：ExamRepository汎用化

### 現状

問題データは`secondClassElectricianQuestions`に固定されている。

### 将来

資格IDから問題を取得するAPIへ変更する。

```dart
questionsFor(
  qualificationId
)
```

例：

```dart
Map<String, List<ExamQuestionModel>>
```

対応予定資格：

- 第二種電気工事士
- 第一種電気工事士
- 2級施工管理技士
- 1級施工管理技士
- 工事担任者
- 電験三種

## Future Task 006：信頼度システム

`PlayerModel`へ`int trust`を追加する。

- 初期値：50
- 案件成功：+1
- 案件失敗：-5

利用予定：

- 昇格判定
- 転職イベント
- 指名案件
- Sランク案件
- エンディング条件

## Future Task 007：高位資格による案件解放

### 実装済み

第二種電気工事士の取得で住宅電気工事を解放する。

### 将来追加

- 第一種電気工事士：工場電気工事
- 電験三種：高圧受電設備
- 総合通信：通信工事

資格と案件カテゴリを対応付ける。

## Future Task 008：出張案件システム

### 解放条件

軽バンを保有していること。

### 解放案件

- 県外案件
- 離島案件
- 災害復旧案件

### 特徴

- 高報酬
- 高経験値
- 高体力消費

将来のイベントシステムと連携する。

## Future Task 009：エンディングシステム

### トロフィー

#### 人生完走

条件：65歳到達

#### 全資格制覇

条件：資格コンプリート

#### レジェンド電通士

条件：

- 人生完走
- 全資格制覇

達成時に隠しエンディングを解放する。

## 推奨実装順

### Phase4

1. 信頼度システム
2. 工具システム強化
3. 案件評価システム（S/A/B/C/D）
4. 役職システム接続
5. 第一種電気工事士実装
6. 出張案件システム
7. エンディングシステム
