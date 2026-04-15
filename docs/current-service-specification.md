# Travel Logs 現行サービス設計書・仕様書

- 作成日: 2026-04-15
- 対象リポジトリ: `travel-logs`
- 対象実装: 現在の `main` ワークツリー上のコードベース
- 本書の目的: 現行サービスの仕様、状態、データ構造、制約、既知差分を実装準拠で記録する

## 1. サービス概要

`Travel Logs` は、旅行計画を「本棚」形式で管理し、旅程編集、地図確認、予算管理、当日用ブリーフ、旅行後レポートまでを単一のフロントエンドで扱う Next.js アプリである。

主要な特徴:

- 旅行一覧を本棚風 UI で表示
- 旅程を日別タイムラインで編集
- スポット、移動、エリアの 3 種類のノードを管理
- 地図上でスポット順と移動経路を確認
- 予算と人数に連動した支出集計
- `Trip Brief` で当日用の要約表示
- レポート画面で移動距離・支出を可視化
- JSON の取込・保存によるデータエクスポート/インポート

## 2. 現在のシステム状態

### 2.1 稼働形態

現状はローカル実行主体のクライアントアプリであり、永続データベース、認証、サーバーサイドの業務 API は存在しない。

- アプリ状態の中心: `TripProvider` (`lib/trip-context.tsx`)
- 初期データ: `lib/mock-data.ts` と `test2.json`
- 実行時永続化: `localStorage` (`travel-logs.trips.v1`)
- 外部 API: Foursquare Places 検索 API のみ

同梱データの現況:

- `test2.json` は空配列
- 実質的な初期旅行データは `lib/mock-data.ts` の 3 件
- 既定 trip ID:
  - `hakone-weekend`
  - `kyoto-family`
  - `okinawa-vacation`

### 2.2 README との差分

README では「リロードで初期データに戻る」と記載されているが、現在の実装では `localStorage` に保存されるため、同一ブラウザでは編集内容が維持される。

### 2.3 配信モード

配信モードは 2 系統ある。

- 通常 Next.js 実行
- GitHub Pages / PR Preview 向け静的エクスポート

静的配信時は `next.config.mjs` により以下が有効になる。

- `output: 'export'`
- `trailingSlash: true`
- `basePath` の自動推定

### 2.4 現在の技術的注意点

- `next.config.mjs` で `typescript.ignoreBuildErrors: true` が有効
- つまり本番ビルド時に TypeScript エラーを無視する設定
- 画像は `images.unoptimized: true`
- フォントは `Geist`, `Geist Mono`, `Noto Serif JP` を読み込む
- Vercel Analytics を組み込み済み

## 3. アーキテクチャ設計

### 3.1 構成

- フロントエンド: Next.js App Router
- UI: React 19 + Tailwind CSS + shadcn/ui 系コンポーネント
- グラフ: Recharts
- 地図: Leaflet + react-leaflet
- バリデーション/JSON 正規化: Zod

### 3.2 レイヤ構成

| レイヤ | 主要ファイル | 役割 |
| --- | --- | --- |
| Routing | `app/**` | 画面ルーティング、API route |
| Feature UI | `components/**` | 画面ごとの表示・入力 |
| Shared UI | `components/ui/**` | 汎用 UI プリミティブ |
| Application State | `lib/trip-context.tsx` | 旅行データの保持、更新 API |
| Domain | `lib/types.ts`, `lib/timeline-nodes.ts`, `lib/move-path.ts` | ドメイン型、変換、派生計算 |
| Serialization | `lib/trip-json.ts`, `lib/trip-json-schema.ts` | JSON 取込/保存、スキーマ定義 |
| Static Seed | `lib/mock-data.ts`, `lib/static-trips.ts`, `test2.json` | 初期投入データ |

### 3.3 状態管理方針

グローバル状態は React Context で保持する。

- `trips: Trip[]` を単一ソースとして保持
- 派生情報は各画面で都度計算
- 旅程は `nodes` を主モデル、`spots` を互換モデルとして併存
- 変更はすべて `TripContext` の操作関数経由

## 4. 画面・ルーティング仕様

## 4.1 ルート一覧

| パス | 画面名 | 主目的 |
| --- | --- | --- |
| `/` | 本棚 | 旅行一覧、作成、削除、JSON 取込/保存 |
| `/trip/[id]/edit` | 旅程編集 | タイムライン表示/編集 |
| `/trip/[id]/brief` | Trip Brief | 当日向けの要約表示 |
| `/trip/[id]/navigate` | ナビ | 地図、現在時刻、次スポット、移動確認 |
| `/trip/[id]/budget` | 予算管理 | 予算・人数編集、支出追加/削除 |
| `/trip/[id]/report` | レポート | 集計値、移動/支出チャート、アーカイブ |
| `/api/spot-search` | スポット検索 API | Foursquare 検索プロキシ |

## 4.2 ルーティング上の特殊仕様

静的配信対応のため、実際の画面遷移は固定の fallback ID を使う。

- fallback ID: `hakone-weekend`
- 実 trip ID は query string の `tripId` で受け渡す

例:

```text
/trip/hakone-weekend/edit?tripId=kyoto-family
```

仕様上の意味:

- `app/trip/[id]/layout.tsx` の `generateStaticParams()` は静的 trip ID 群だけを列挙
- 実データ参照は `resolveTripIdFromSearch()` で query 優先
- 静的 export でも任意 trip を単一テンプレートに流し込める

## 4.3 画面仕様

### 本棚 `/`

提供機能:

- 旅行一覧表示
- 計画中/旅行中/アーカイブの分類表示
- 新規旅行作成
- 旅行削除
- 全旅行 JSON エクスポート
- JSON インポート

制約:

- PR Preview では新規旅行作成とスポット検索を無効化する設計
- 判定フラグ: `NEXT_PUBLIC_GITHUB_PAGES_PR_PREVIEW === '1'`

### 旅程編集 `/trip/[id]/edit`

提供機能:

- 表示モード/編集モード切替
- Day 単位のタイムライン表示
- スポット追加/編集/削除
- 移動追加/編集/削除
- エリア追加/削除
- スキマ時間への挿入 UI
- デスクトップでは右サイドバー、モバイルではダイアログで編集

仕様上の注意:

- スポット編集は `Spot` を更新
- 移動/エリア編集は `TimelineNode` を更新
- AreaNode は編集 UI がなく、追加と削除のみ

### Trip Brief `/trip/[id]/brief`

提供機能:

- 次のスポット表示
- 日別切替
- 当日ノード一覧
- リスクレベル表示
- 予算使用率の簡易表示
- ノート抽出

リスク分類:

- `relaxed`
- `balanced`
- `tight`

### ナビ `/trip/[id]/navigate`

提供機能:

- 地図表示
- スポット順マーカー表示
- 移動経路ポリライン表示
- 現在日時表示
- 次スポット表示
- 移動中判定
- スポットカードのスワイプ/前後移動

仕様上の注意:

- Leaflet はクライアントサイドのみで読み込み
- OpenStreetMap タイルを使用

### 予算 `/trip/[id]/budget`

提供機能:

- 予算編集
- 人数編集
- 支出追加/削除
- カテゴリ別フィルタ
- 合計支出、残予算、1人あたり概算の表示

重要仕様:

- 予算/人数保存時、全支出の `adultCount`, `childCount`, `total` を再計算する
- 支出入力は 1 人分単価ベース

### レポート `/trip/[id]/report`

提供機能:

- 総移動距離
- 総支出
- 訪問スポット数
- 旅行日数
- 予算使用率
- 1日あたり支出/距離
- コスト効率
- 日別移動距離チャート
- 移動手段別距離チャート
- 支出カテゴリ別チャート
- アーカイブ操作

## 5. ドメインモデル仕様

## 5.1 列挙型

### `TripStatus`

| 値 | 意味 |
| --- | --- |
| `planning` | 計画中 |
| `traveling` | 旅行中 |
| `archived` | アーカイブ |

### `TransportType`

| 値 |
| --- |
| `train` |
| `limited_express` |
| `shinkansen` |
| `bus` |
| `car` |
| `walk` |
| `ferry` |
| `plane` |
| `taxi` |
| `bicycle` |
| `ropeway` |

### `ExpenseCategory`

| 値 | ラベル |
| --- | --- |
| `transport` | 交通費 |
| `accommodation` | 宿泊費 |
| `activity` | アクティビティ |
| `food` | 食事 |
| `other` | その他 |

## 5.2 `Trip` スキーマ

| フィールド | 型 | 必須 | 説明 |
| --- | --- | --- | --- |
| `id` | `string` | 必須 | 旅行 ID |
| `title` | `string` | 必須 | 表示名 |
| `destination` | `string` | 必須 | 行き先 |
| `coverImage` | `string` | 必須 | カバー画像 URL |
| `startDate` | `YYYY-MM-DD` | 必須 | 開始日 |
| `endDate` | `YYYY-MM-DD` | 必須 | 終了日 |
| `status` | `TripStatus` | 必須 | 旅行状態 |
| `members.adults` | `integer >= 1` | 必須 | 大人人数 |
| `members.children` | `integer >= 0` | 必須 | 子供人数 |
| `budget` | `number >= 0` | 必須 | 総予算 |
| `nodes` | `TimelineNode[]` | 必須 | 新タイムラインモデル |
| `spots` | `Spot[]` | 必須 | 旧互換モデル |
| `expenses` | `Expense[]` | 必須 | 支出一覧 |

## 5.3 タイムラインモデル

現行実装は `nodes` と `spots` の二重管理である。

- 正方向: 画面表示は原則 `nodes` ベース
- 互換: 旧 UI/既存データ取込のため `spots` を保持
- 正規化時: どちらかが欠けていても相互導出する

### `SpotNode`

| フィールド | 型 | 説明 |
| --- | --- | --- |
| `type` | `'spot'` | ノード種別 |
| `id` | `string` | スポット ID |
| `name` | `string` | 名称 |
| `time` | `HH:mm` | 開始時刻 |
| `endTime` | `HH:mm` | 終了時刻 |
| `day` | `integer >= 1` | 旅行何日目か |
| `address` | `string` | 住所 |
| `lat` | `number` | 緯度 |
| `lng` | `number` | 経度 |
| `image` | `string` | 画像 URL |
| `notes` | `string` | メモ |

### `MoveNode`

| フィールド | 型 | 説明 |
| --- | --- | --- |
| `type` | `'move'` | ノード種別 |
| `id` | `string` | 移動 ID |
| `name` | `string` | 移動名 |
| `time` | `HH:mm` | 開始時刻 |
| `endTime` | `HH:mm` | 終了時刻 |
| `day` | `integer >= 1` | 旅行何日目か |
| `transport` | `TransportType` | 移動手段 |
| `distance` | `number >= 0` | 距離 km |
| `image` | `string` | 画像 URL |
| `notes` | `string` | メモ |
| `fromLat` | `number?` | 出発緯度 |
| `fromLng` | `number?` | 出発経度 |
| `toLat` | `number?` | 到着緯度 |
| `toLng` | `number?` | 到着経度 |
| `path` | `{ lat, lng }[]?` | 中間経路点 |

### `AreaNode`

| フィールド | 型 | 説明 |
| --- | --- | --- |
| `type` | `'area'` | ノード種別 |
| `id` | `string` | エリア ID |
| `name` | `string` | エリア名 |
| `time` | `HH:mm` | 開始時刻 |
| `endTime` | `HH:mm` | 終了時刻 |
| `day` | `integer >= 1` | 旅行何日目か |
| `spotNames` | `string[]` | エリア内候補スポット名 |
| `notes` | `string` | メモ |

## 5.4 旧互換モデル `Spot`

旧モデルではスポット自身が流入移動情報を持つ。

| フィールド | 型 | 説明 |
| --- | --- | --- |
| `id` | `string` | ID |
| `name` | `string` | 名称 |
| `time` | `HH:mm` | 開始時刻 |
| `endTime` | `HH:mm` | 終了時刻 |
| `day` | `integer >= 1` | 日数 |
| `address` | `string` | 住所 |
| `lat` | `number` | 緯度 |
| `lng` | `number` | 経度 |
| `image` | `string` | 画像 |
| `notes` | `string` | メモ |
| `transport` | `TransportType` | このスポットへ来る移動手段 |
| `distance` | `number >= 0` | このスポットへ来る距離 |

## 5.5 `Expense`

| フィールド | 型 | 説明 |
| --- | --- | --- |
| `id` | `string` | 支出 ID |
| `category` | `ExpenseCategory` | カテゴリ |
| `name` | `string` | 名目 |
| `adultPrice` | `number >= 0` | 大人単価 |
| `childPrice` | `number >= 0` | 子供単価 |
| `adultCount` | `integer >= 0` | 対象大人数 |
| `childCount` | `integer >= 0` | 対象子供人数 |
| `total` | `number >= 0` | 合計金額 |

計算式:

```text
total = adultPrice * adultCount + childPrice * childCount
```

## 6. JSON 仕様

## 6.1 正式フォーマット

JSON の正式フォーマットは `Trip[]` の配列であり、JSON Schema は `lib/trip-json-schema.ts` で定義される。

トップレベル:

```json
[
  {
    "id": "trip-id",
    "title": "箱根温泉旅行",
    "destination": "箱根",
    "coverImage": "https://...",
    "startDate": "2026-03-14",
    "endDate": "2026-03-15",
    "status": "planning",
    "members": { "adults": 2, "children": 0 },
    "budget": 60000,
    "nodes": [],
    "spots": [],
    "expenses": []
  }
]
```

## 6.2 バリデーション仕様

- 日付形式: `^\d{4}-\d{2}-\d{2}$`
- 時刻形式: `^([01]\d|2[0-3]):[0-5]\d$`
- 緯度: `-90 .. 90`
- 経度: `-180 .. 180`
- `additionalProperties: false`

## 6.3 正規化仕様

`parseTripsFromJson()` は次を実行する。

1. JSON parse
2. Zod で検証
3. 欠損 ID 補完
4. `nodes` または `spots` から相互導出
5. `expenses.total` の再計算
6. 並び順正規化

補足:

- `nodes` が空なら `spots` から構築
- `spots` が空なら `nodes` から導出
- `expenses.total` は入力値があっても再計算される

## 7. 状態管理 API 仕様

`TripContext` は以下を公開する。

| 関数 | 役割 |
| --- | --- |
| `getTrip(id)` | 旅行取得 |
| `addTrip(...)` | 旅行作成 |
| `updateTrip(id, updates)` | 旅行更新 |
| `updateBudgetAndMembers(tripId, updates)` | 予算/人数更新と支出再計算 |
| `deleteTrip(id)` | 旅行削除 |
| `addSpot(tripId, spot)` | スポット追加 |
| `updateSpot(tripId, spotId, updates)` | スポット更新 |
| `removeSpot(tripId, spotId)` | スポット削除 |
| `addNode(tripId, node)` | ノード追加 |
| `updateNode(tripId, nodeId, updates)` | 移動/エリア更新 |
| `removeNode(tripId, nodeId)` | ノード削除 |
| `addExpense(tripId, expense)` | 支出追加 |
| `removeExpense(tripId, expenseId)` | 支出削除 |
| `archiveTrip(tripId)` | アーカイブ化 |
| `appendTrips(nextTrips)` | ID 重複回避付き追加取込 |
| `replaceTrips(nextTrips)` | 全置換 |

### 7.1 ID 採番

| 対象 | 形式 |
| --- | --- |
| Trip | `trip-${Date.now()}` |
| Spot | `spot-${Date.now()}` |
| Node | `${type}-${Date.now()}` |
| Expense | `exp-${Date.now()}` |

インポート時の重複 Trip ID は `-imported-${n}` を付与する。

## 8. 主要ロジック仕様

## 8.1 タイムライン構築

`buildTimelineNodesFromLegacySpots()` の仕様:

- `spots` を日付・時刻順にソート
- 前スポットからの移動距離が `> 0` の場合、`move` ノードを生成
- 各 `spot` を `spot` ノードへ変換
- `move -> spot` の並びで `nodes` を構築

## 8.2 予算再計算

`updateBudgetAndMembers()` の仕様:

- `adults` は最低 1
- `children` は最低 0
- `budget` は最低 0
- 旅行配下の全 `Expense` を新人数で再計算

## 8.3 Brief 判定

`Trip Brief` は以下を派生計算する。

- `todayDay`: 旅行開始日と現在日付の差分から算出
- `nextSpot`: 今日以降の最初のスポット
- `riskLevel`:
  - `tight`: ノード数 7 以上、または移動距離 25km 以上、またはスポット数 5 以上
  - `relaxed`: ノード数 3 以下、かつ移動距離 8km 以下、かつスポット数 2 以下
  - それ以外は `balanced`

## 8.4 地図経路生成

`buildMovePathPoints()` の仕様:

- `from/to` アンカーと `path` 中間点を結合
- 連続重複点は除去
- 編集 UI では始点終点を除いた中間点のみを編集対象とする

## 9. API 仕様

## 9.1 `GET /api/spot-search`

Foursquare Places API のプロキシ兼整形 API。

### クエリ

| パラメータ | 必須 | 説明 |
| --- | --- | --- |
| `q` | 条件付き | 検索文字列。`fsq_id` が無い場合は 2 文字以上必要 |
| `fsq_id` | 条件付き | Foursquare place ID。詳細取得モード |
| `limit` | 任意 | 1..10、デフォルト 6 |
| `lang` | 任意 | デフォルト `ja` |
| `ll` | 任意 | 緯度経度バイアス |
| `radius` | 任意 | 検索半径 |
| `session_token` | 任意 | Foursquare autocomplete 用セッショントークン |

### 正常レスポンス

検索時:

```json
{
  "results": [
    {
      "id": "foursquare-xxx",
      "fsqId": "xxx",
      "name": "清水寺",
      "address": "京都府京都市...",
      "lat": 35.0,
      "lng": 135.0,
      "source": "foursquare"
    }
  ],
  "provider": "foursquare"
}
```

詳細取得時:

```json
{
  "place": {
    "id": "foursquare-xxx",
    "fsqId": "xxx",
    "name": "清水寺",
    "address": "京都府京都市...",
    "lat": 35.0,
    "lng": 135.0,
    "source": "foursquare"
  },
  "provider": "foursquare"
}
```

### エラーレスポンス

| HTTP | 条件 | 例 |
| --- | --- | --- |
| `500` | API キー未設定 | `{ "error": "Foursquare API key is not configured" }` |
| `502` | 上流 API 失敗 | `{ "error": "spot search failed" }` |

### 環境変数

| 変数 | 用途 |
| --- | --- |
| `FOURSQUARE_SERVICE_API_KEY` | 推奨 API キー |
| `FOURSQARE_SERVICE_API_KEY` | 綴り違い互換 |
| `FOURSQUARE_API_KEY` | 代替 API キー |
| `FOURSQUARE_API_VERSION` | API バージョン |
| `FOURSQUARE_SEARCH_LL` | 位置バイアス |
| `FOURSQUARE_SEARCH_RADIUS` | 半径 |
| `NEXT_PUBLIC_ENABLE_SPOT_SEARCH` | `0` で検索 UI を無効化 |

## 10. 永続化・データライフサイクル

### 読み込み順

1. `staticTrips` を初期 state としてロード
2. クライアントマウント後に `localStorage` から `travel-logs.trips.v1` を読込
3. 読込成功時は state を置換

### 保存契約

- `trips` 更新後、`stringifyTrips()` を通して `localStorage` に保存
- 保存データは正規化済み JSON

### インポート契約

- ユーザーが JSON ファイルを選択
- `parseTripsFromJson()` で検証・正規化
- 既存 trip に対して append
- ID 衝突時は自動リネーム

## 11. 非機能仕様

### UI/UX

- モバイルファースト
- Bottom Navigation で主要画面を横断
- 編集 UI はモバイルとデスクトップで表示形態を切替

### パフォーマンス

- 地図は dynamic import によりクライアント遅延読込
- グラフは必要画面のみ描画

### 可用性

- バックエンド障害は Foursquare 検索のみに限定
- 検索不能でも手入力でスポット登録可能

## 12. 既知の制約・未解決事項

### 実装上の制約

- 認証なし
- 複数端末同期なし
- サーバー永続化なし
- テスト基盤なし
- TypeScript build error 無視設定あり

### データモデル上の制約

- `nodes` と `spots` の二重管理を継続中
- `AreaNode` は更新 API がなく、編集 UI 非対応
- `Spot` 編集時と `MoveNode` 編集時で同期責務が分散している

### ルーティング上の制約

- 静的 export 対応のため URL の path ID と実データ ID が一致しない場合がある
- 実 trip ID は `tripId` query に依存

### ドキュメント差分

- README の永続化説明は現実装と不一致

## 13. 今後の改善候補

- `nodes` への完全統一と `spots` 互換層の解消
- `AreaNode` 編集対応
- 永続化のバックエンド化
- 共有/認証
- テスト導入
- TypeScript build error の解消と `ignoreBuildErrors` 廃止

## 14. 参照実装

- `app/page.tsx`
- `app/trip/[id]/edit/page.tsx`
- `app/trip/[id]/brief/page.tsx`
- `app/trip/[id]/navigate/page.tsx`
- `app/trip/[id]/budget/page.tsx`
- `app/trip/[id]/report/page.tsx`
- `app/api/spot-search/route.ts`
- `lib/types.ts`
- `lib/trip-context.tsx`
- `lib/trip-json.ts`
- `lib/trip-json-schema.ts`
- `lib/timeline-nodes.ts`
- `lib/move-path.ts`
