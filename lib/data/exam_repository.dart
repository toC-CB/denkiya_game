import 'dart:math';

import '../models/exam_question_model.dart';
import '../models/qualification_model.dart';

class ExamRepository {
  static const int passingScore = 7;

  static const List<ExamQuestionModel> secondClassElectricianQuestions = [
    ExamQuestionModel(
      id: 'second_class_001',
      question: '電気工事の作業前、安全確認として適切なものはどれですか。',
      answer: '電源の遮断と無電圧の確認',
      choices: [
        '電源の遮断と無電圧の確認',
        '作業後の工具点検',
        '照明器具の型番確認',
        '材料の数量確認',
        '作業場所の清掃予定',
        '図面の縮尺確認',
        '施工日報の記入',
        '工具の色分け確認',
        '作業時間の記録',
        '完成写真の撮影',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_002',
      question: '漏電遮断器の主な役割はどれですか。',
      answer: '漏電を検知したときに回路を遮断する',
      choices: [
        '漏電を検知したときに回路を遮断する',
        '電線の長さを測定する',
        '室内の照度を調整する',
        '電力量を記録する',
        '電圧を一定に保つ',
        '配線図を保存する',
        '工具の温度を測定する',
        '作業時間を計測する',
        '器具の色を識別する',
        '材料の数量を数える',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_003',
      question: '接地線を設ける目的として適切なものはどれですか。',
      answer: '漏電時の電流経路を確保し保護装置の動作を助ける',
      choices: [
        '漏電時の電流経路を確保し保護装置の動作を助ける',
        '照明の明るさを調整する',
        '配線の色を統一する',
        '電線の長さを短くする',
        '電力量を小さくする',
        '器具の設置高さを決める',
        '作業日を記録する',
        '材料の重さを測る',
        '図面の縮尺を変更する',
        '工具の保管場所を示す',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_004',
      question: '配線用遮断器の主な役割はどれですか。',
      answer: '過電流から電路を保護する',
      choices: [
        '過電流から電路を保護する',
        '電線の絶縁抵抗を測定する',
        '室内の温度を調整する',
        '照明の色を選択する',
        '電力量を表示する',
        '作業日報を作成する',
        '電線の長さを記録する',
        '工具の使用回数を記録する',
        '器具の設置位置を示す',
        '材料の数量を確認する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_005',
      question: '絶縁抵抗測定で確認するものはどれですか。',
      answer: '電路の絶縁状態',
      choices: [
        '電路の絶縁状態',
        '電線の長さ',
        '室内の照度',
        '工具の重量',
        'コンセントの色',
        '作業時間',
        '材料の数量',
        '器具の製造年',
        '図面の縮尺',
        '電力量の合計',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_006',
      question: '単線結線図が示す内容として適切なものはどれですか。',
      answer: '電気機器や回路の接続関係',
      choices: [
        '電気機器や回路の接続関係',
        '建物の室温変化',
        '材料の発注履歴',
        '作業員の勤務時間',
        '工具の保管棚',
        '照明器具の色見本',
        '建物の清掃予定',
        '電線の製造工程',
        '作業場所の騒音記録',
        '設備の購入価格',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_007',
      question: '分岐回路について適切な説明はどれですか。',
      answer: '幹線から分かれ、負荷へ電力を供給する回路',
      choices: [
        '幹線から分かれ、負荷へ電力を供給する回路',
        '建物の外壁を支える構造',
        '工具を充電するための棚',
        '照明の明るさを記録する表',
        '電線の製造番号一覧',
        '作業員の資格証明書',
        '器具の色を決める規則',
        '材料の運搬経路',
        '室内の温度を記録する装置',
        '工事写真の保存場所',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_008',
      question: '電線の許容電流を考える際に適切なものはどれですか。',
      answer: '電線の種類や施工条件などを考慮する',
      choices: [
        '電線の種類や施工条件などを考慮する',
        '工具の色だけで判断する',
        '作業時間だけで決める',
        '図面の縮尺だけで決める',
        '室内の照明色で判断する',
        '材料の購入日で決める',
        '作業員の人数だけで決める',
        '器具の外観だけで判断する',
        '建物の階数だけで決める',
        '工事写真の枚数で判断する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_009',
      question: '検電器を使用する主な目的はどれですか。',
      answer: '電路の電圧の有無を確認する',
      choices: [
        '電路の電圧の有無を確認する',
        '電線の長さを測定する',
        '照明の色を調整する',
        '材料の重さを量る',
        '作業時間を記録する',
        '工具の使用回数を数える',
        '器具の設置高さを測る',
        '図面の縮尺を確認する',
        '電力量を積算する',
        '作業場所の温度を測る',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_010',
      question: '電気工事士の資格を確認するときに大切なことはどれですか。',
      answer: '工事の種類に対応する資格の範囲を確認する',
      choices: [
        '工事の種類に対応する資格の範囲を確認する',
        '工具の購入価格を確認する',
        '作業場所の照明色を確認する',
        '電線の製造年だけを確認する',
        '図面の用紙サイズを確認する',
        '工事写真の保存形式を確認する',
        '材料の運搬方法だけを確認する',
        '作業員の勤務時間を確認する',
        '器具の色だけを確認する',
        '建物の完成予定日だけを確認する',
      ],
    ),
  ];

  static const List<ExamQuestionModel>
  secondClassElectricalConstructionManagementQuestions = [
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_001',
      question: '電気工事の着工前に最初に確認する内容として適切なものはどれですか。',
      answer: '設計図書と現地の施工条件',
      choices: [
        '設計図書と現地の施工条件',
        '完成後の保守契約だけ',
        '作業員の通勤経路だけ',
        '近隣店舗の営業時間',
        '工具の購入時期',
        '竣工後の電気料金',
        '作業員の昼食場所',
        '建物の広告内容',
        '工事とは無関係な備品一覧',
        '会社の年間行事',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_002',
      question: '工程に遅れが発生した場合の対応として適切なものはどれですか。',
      answer: '原因と後続工程への影響を確認し、関係者と調整する',
      choices: [
        '原因と後続工程への影響を確認し、関係者と調整する',
        '遅れを記録せず予定表をそのままにする',
        '安全確認を省略して作業時間を短縮する',
        '関係する作業をすべて中止する',
        '施工図を確認せず作業内容を変更する',
        '他業種の作業場所を無断で使用する',
        '検査を省いて次の工程へ進む',
        '作業員を無計画に増員する',
        '材料の確認を後回しにする',
        '遅れの原因を作業員だけに負わせる',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_003',
      question: '施工後に隠れてしまう配線の品質確認として適切なものはどれですか。',
      answer: '隠蔽前に所定の検査を行い、結果を記録する',
      choices: [
        '隠蔽前に所定の検査を行い、結果を記録する',
        '仕上げ後に目視できる部分だけ確認する',
        '検査を省略し竣工時に推測する',
        '検査記録を作らず口頭で済ませる',
        '他の現場の検査結果を転記する',
        '材料の納品書だけで品質を判断する',
        '工事写真を撮らずに施工を進める',
        '検査前に配線をすべて隠す',
        '施工図と異なる場合も記録しない',
        '作業員の経験年数だけで合否を決める',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_004',
      question: '作業開始前の安全ミーティングで確認する内容として適切なものはどれですか。',
      answer: '当日の作業手順、危険要因、必要な安全対策',
      choices: [
        '当日の作業手順、危険要因、必要な安全対策',
        '前日の売上だけ',
        '作業員の私用の予定',
        '完成後の設備の電気料金',
        '工事と無関係な社内行事',
        '工具の購入価格だけ',
        '施工図の保管年数だけ',
        '建物の利用者数の予測だけ',
        '作業後の打ち上げ場所',
        '現場周辺の娯楽施設',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_005',
      question: '電気設備材料の受入れ時に確認する内容として適切なものはどれですか。',
      answer: '仕様、数量、外観に問題がないか',
      choices: [
        '仕様、数量、外観に問題がないか',
        '納品車両の燃料残量',
        '運転手の勤務予定',
        '材料の広告価格だけ',
        '倉庫の壁の色',
        '材料を使用する作業員の通勤時間',
        '工事とは無関係な備品の数量',
        '納品書の文字の大きさだけ',
        '工事完了後の保守担当者の人数',
        '施工場所の周辺店舗の営業時間',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_006',
      question: '設計変更が必要になった場合の対応として適切なものはどれですか。',
      answer: '影響を確認し、所定の承認を得て変更内容を記録する',
      choices: [
        '影響を確認し、所定の承認を得て変更内容を記録する',
        '現場判断だけで施工図を変更する',
        '変更内容を関係者に伝えず施工する',
        '変更後の検査をすべて省略する',
        '変更前の図面を破棄して記録を残さない',
        '費用や工程への影響を確認しない',
        '別現場の図面を流用する',
        '変更に関係しない作業もすべて中止する',
        '材料を確認せず代替品にする',
        '完成後に変更の有無を判断する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_007',
      question: '他業種と同じ場所で作業する場合の調整として適切なものはどれですか。',
      answer: '作業範囲、作業時間、危険箇所を事前に共有する',
      choices: [
        '作業範囲、作業時間、危険箇所を事前に共有する',
        '相手の作業予定を確認せず同時に作業する',
        '他業種の資材を無断で移動する',
        '作業場所を現場の許可なく変更する',
        '危険箇所を知らせず作業を始める',
        '調整記録を残さず口頭だけで済ませる',
        '他業種の検査を電気工事の検査に置き換える',
        '作業員同士の連絡を禁止する',
        '工程表を共有せず施工を進める',
        '問題が起きてから初めて関係者へ連絡する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_008',
      question: '工事写真を施工記録として有効に残す方法はどれですか。',
      answer: '撮影対象、位置、工程が分かるように記録する',
      choices: [
        '撮影対象、位置、工程が分かるように記録する',
        '現場全体を遠くから一枚だけ撮影する',
        '撮影日や場所を記録しない',
        '完成後に施工中の写真を作成する',
        '不具合箇所を写真から除外する',
        '他の現場の写真を使用する',
        '写真の対象を説明せず保存する',
        '検査前の状態を撮影しない',
        '施工記録と関係のない写真だけを保存する',
        '写真を撮影後すぐにすべて削除する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_009',
      question: '建設副産物が発生した場合の管理として適切なものはどれですか。',
      answer: '分別し、法令や現場ルールに従って処理を記録する',
      choices: [
        '分別し、法令や現場ルールに従って処理を記録する',
        '種類を確認せずすべて一般ごみにする',
        '処理記録を残さず現場外へ持ち出す',
        '他の現場の処理記録を使用する',
        '発生量を確認せず保管し続ける',
        '指定場所以外へ埋める',
        '材料と廃棄物を区別せず保管する',
        '処理方法を作業員個人に任せる',
        '廃棄物を通路に置いたままにする',
        '処理業者の確認を省略する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_electrical_construction_management_010',
      question: '工事完成時に引き渡す資料として適切なものはどれですか。',
      answer: '完成図書、試験記録、取扱説明書など',
      choices: [
        '完成図書、試験記録、取扱説明書など',
        '作業員個人の勤務記録だけ',
        '未承認の設計変更案だけ',
        '工事と関係のない社内資料',
        '材料の広告パンフレットだけ',
        '検査前の未完成図だけ',
        '他現場の完成写真だけ',
        '未確認の試験結果だけ',
        '工事中に発生した私物一覧',
        '施工記録を含まない請求書だけ',
      ],
    ),
  ];

  static const List<ExamQuestionModel>
  secondClassTelecommunicationConstructionManagementQuestions = [
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_001',
      question: '光ファイバー接続作業で重要な管理項目はどれですか。',
      answer: '端面の清掃と接続状態の確認',
      choices: [
        '端面の清掃と接続状態の確認',
        'ケーブル外被の色だけ',
        '作業場所の照明器具の型番',
        '接続作業員の通勤経路',
        'ラックの塗装色だけ',
        '工事車両の燃料残量',
        '工具の購入時期',
        '作業場所の広告掲示',
        '完成後の通信料金',
        'ケーブルの保管棚の高さだけ',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_002',
      question: '光ファイバーケーブルを敷設する際の注意点はどれですか。',
      answer: '許容曲げ半径を守り、過度な張力を避ける',
      choices: [
        '許容曲げ半径を守り、過度な張力を避ける',
        '曲げ半径を小さくして配線を短くする',
        'ケーブルを強く引けば施工品質が上がる',
        'ケーブルの仕様を確認せず敷設する',
        '接続部を施工後に踏みつけて固定する',
        'ケーブルを熱源に密着させる',
        '余長をすべて切り捨てる',
        'ケーブルの端部を無保護で放置する',
        '他設備の配線に結束して負荷をかける',
        '敷設経路を記録しない',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_003',
      question: 'LAN配線の施工後に行う確認として適切なものはどれですか。',
      answer: '配線試験を行い、結果を記録する',
      choices: [
        '配線試験を行い、結果を記録する',
        '外観だけ確認して試験を省略する',
        '他の配線の試験結果を転記する',
        '接続先を確認せず通電する',
        '試験結果を記録せず口頭で報告する',
        'ラベルをすべて外して引き渡す',
        '試験前に配線を隠蔽する',
        '通信機器の型番だけで合否を判断する',
        'ケーブルの長さだけで通信品質を判断する',
        '利用者に試験を依頼する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_004',
      question: '通信機器をラックに設置する前に確認する内容はどれですか。',
      answer: '設置位置、電源、接地、放熱条件',
      choices: [
        '設置位置、電源、接地、放熱条件',
        'ラックの広告表示だけ',
        '作業員の勤務時間だけ',
        '機器の外箱の色だけ',
        '通信料金の支払方法',
        '建物の清掃予定だけ',
        '機器の購入店舗の営業時間',
        'ケーブルの製造年だけ',
        '作業場所からの通勤距離',
        '機器の販売価格だけ',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_005',
      question: '通信ケーブルの両端に表示を付ける主な目的はどれですか。',
      answer: '配線先を識別し、保守や試験を容易にする',
      choices: [
        '配線先を識別し、保守や試験を容易にする',
        'ケーブルの通信速度を上げる',
        'ケーブルの許容曲げ半径を変える',
        '機器の消費電力を下げる',
        '建物の室温を一定にする',
        'ケーブルの長さを自動で調整する',
        '光信号を電気信号へ変換する',
        '通信機器の接地を不要にする',
        '配線試験を省略する',
        '機器の設置位置を変更する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_006',
      question: '光通信回線の損失を確認する測定器として適切なものはどれですか。',
      answer: '光パワーメーター',
      choices: [
        '光パワーメーター',
        'クランプメーター',
        '接地抵抗計',
        '騒音計',
        '照度計',
        '巻尺',
        '温度計',
        'トルクレンチ',
        '絶縁抵抗計',
        '風速計',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_007',
      question: '通信工事の施工図を変更する場合の対応として適切なものはどれですか。',
      answer: '変更内容を承認・記録し、関係者へ共有する',
      choices: [
        '変更内容を承認・記録し、関係者へ共有する',
        '現場判断だけで図面を変更し共有しない',
        '変更前の図面をすべて破棄する',
        '変更箇所を記録せず施工を続ける',
        '別現場の図面に差し替える',
        '試験結果を確認せず変更を確定する',
        '利用者へ知らせず接続先を変更する',
        '変更後の施工状態を撮影しない',
        '変更に関係する機器の仕様を確認しない',
        '竣工後に変更の有無を判断する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_008',
      question: '既設通信設備の近くで作業する場合の安全管理として適切なものはどれですか。',
      answer: '既設設備と作業範囲を確認し、損傷防止策を共有する',
      choices: [
        '既設設備と作業範囲を確認し、損傷防止策を共有する',
        '既設設備の位置を確認せず穿孔する',
        '通信を停止せず配線を切断する',
        '作業範囲を記録せず施工する',
        '設備管理者への連絡を省略する',
        '既設ケーブルを作業台として使用する',
        '保護措置を外したまま作業する',
        '通信影響を確認せず機器を取り外す',
        '作業員に設備情報を知らせない',
        '損傷後に復旧方法を検討する',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_009',
      question: '通信設備の試験記録に含める内容として適切なものはどれですか。',
      answer: '対象回線、測定条件、測定結果、実施日',
      choices: [
        '対象回線、測定条件、測定結果、実施日',
        '作業員の昼食内容',
        '測定器の色だけ',
        '試験と関係のない社内連絡',
        '工事車両の走行距離だけ',
        '回線名を伏せた測定値だけ',
        '測定結果のない写真だけ',
        '他現場の試験日だけ',
        '設備の広告価格だけ',
        '測定器の保管棚の番号だけ',
      ],
    ),
    ExamQuestionModel(
      id: 'second_class_telecommunication_construction_management_010',
      question: '通信設備の引渡し時に行うこととして適切なものはどれですか。',
      answer: '試験結果と完成図書を確認し、必要な情報を引き渡す',
      choices: [
        '試験結果と完成図書を確認し、必要な情報を引き渡す',
        '未試験の回線を試験済みとして引き渡す',
        '配線表示を外して引き渡す',
        '完成図書を作成せず設備だけ渡す',
        '測定結果を確認せず記録を破棄する',
        '未承認の設計変更を伝えず引き渡す',
        '試験条件を記録から削除する',
        '機器の取扱説明書を廃棄する',
        '他現場の完成資料を代用する',
        '未解決の不具合を報告しない',
      ],
    ),
  ];

  static int choiceCountForStudyDays({
    required int studyDays,
    required QualificationModel qualification,
  }) {
    if (studyDays < 0) {
      throw ArgumentError.value(studyDays, 'studyDays', '0以上を指定してください。');
    }

    if (studyDays <= 3) return 10;
    if (studyDays < qualification.minimumStudyDays) return 5;
    if (studyDays >= qualification.recommendedStudyDays + 10) return 2;
    if (studyDays >= qualification.recommendedStudyDays) return 3;
    return 4;
  }

  static List<String> choicesFor({
    required ExamQuestionModel question,
    required int choiceCount,
    Random? random,
  }) {
    if (!question.choices.contains(question.answer)) {
      throw StateError('問題 ${question.id} に正解が含まれていません。');
    }

    final distractors = question.choices
        .where((choice) => choice != question.answer)
        .toSet()
        .toList();
    if (choiceCount < 2 || choiceCount > distractors.length + 1) {
      throw ArgumentError.value(
        choiceCount,
        'choiceCount',
        '問題で用意されている選択肢数の範囲内を指定してください。',
      );
    }

    final generator = random ?? Random();
    distractors.shuffle(generator);
    final choices = [question.answer, ...distractors.take(choiceCount - 1)];
    choices.shuffle(generator);
    return List.unmodifiable(choices);
  }
}
