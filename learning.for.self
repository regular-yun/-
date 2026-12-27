<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <title>3D 藥學島｜國考探索學習世界</title>
  <style>
    :root {
      --bg-ocean: #0ea5e9;
      --bg-panel: rgba(255, 255, 255, 0.94);
      --text-main: #1e293b;
      --text-sub: #475569;
      --primary: #0284c7;
      --accent-green: #10b981;
      --accent-yellow: #f59e0b;
      --accent-red: #ef4444;
      --border: #cbd5e1;
      --shadow: 0 10px 25px rgba(15, 23, 42, 0.18);
      --radius: 16px;
    }

    * { box-sizing: border-box; margin: 0; padding: 0; -webkit-tap-highlight-color: transparent; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Noto Sans TC", "Microsoft JhengHei", sans-serif;
      background: #0c4a6e;
      color: var(--text-main);
      overflow: hidden;
      height: 100vh;
      width: 100vw;
      user-select: none;
    }

    /* 3D 畫布層 */
    #canvas-container {
      position: fixed;
      inset: 0;
      z-index: 0;
    }

    /* Loading 畫面 */
    #loading-screen {
      position: fixed;
      inset: 0;
      z-index: 9999;
      background: linear-gradient(135deg, #0284c7 0%, #0d9488 100%);
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      color: #fff;
      transition: opacity 0.45s ease;
    }
    .loader-spinner {
      width: 48px; height: 48px;
      border: 5px solid rgba(255,255,255,0.3);
      border-top-color: #fde047;
      border-radius: 50%;
      animation: spin 0.9s linear infinite;
      margin-bottom: 16px;
    }
    @keyframes spin { to { transform: rotate(360deg); } }

    /* 頂部 HUD */
    #hud-top {
      position: fixed;
      top: 12px; left: 12px; right: 12px;
      z-index: 10;
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      pointer-events: none;
      gap: 8px;
      flex-wrap: wrap;
    }
    .hud-group {
      display: flex;
      gap: 8px;
      flex-wrap: wrap;
      pointer-events: auto;
    }
    .hud-btn, .hud-badge {
      background: rgba(255, 255, 255, 0.92);
      border: 1px solid rgba(255,255,255,0.8);
      border-radius: 999px;
      padding: 8px 14px;
      font-size: 13px;
      font-weight: 700;
      color: var(--text-main);
      box-shadow: 0 4px 12px rgba(0,0,0,0.12);
      backdrop-filter: blur(8px);
      display: inline-flex;
      align-items: center;
      gap: 6px;
    }
    .hud-btn { cursor: pointer; transition: transform 0.15s, background 0.15s; }
    .hud-btn:hover { transform: translateY(-1px); background: #fff; }
    .hud-btn.active { background: var(--primary); color: #fff; }

    /* 底部操作提示與麵包屑 */
    #hud-bottom {
      position: fixed;
      bottom: 14px; left: 14px; right: 14px;
      z-index: 10;
      display: flex;
      justify-content: space-between;
      align-items: center;
      pointer-events: none;
      gap: 8px;
      flex-wrap: wrap;
    }
    #breadcrumb {
      pointer-events: auto;
      background: rgba(15, 23, 42, 0.78);
      color: #f8fafc;
      padding: 8px 16px;
      border-radius: 999px;
      font-size: 13px;
      backdrop-filter: blur(8px);
    }
    #hint-bar {
      background: rgba(255, 255, 255, 0.88);
      color: var(--text-sub);
      padding: 6px 14px;
      border-radius: 999px;
      font-size: 12px;
      font-weight: 600;
    }

    /* 3D 浮動標籤層 */
    #labels-layer {
      position: fixed;
      inset: 0;
      z-index: 5;
      pointer-events: none;
      overflow: hidden;
    }
    .world-label {
      position: absolute;
      transform: translate(-50%, -100%);
      background: rgba(255, 255, 255, 0.92);
      color: #0f172a;
      padding: 4px 10px;
      border-radius: 10px;
      font-size: 12px;
      font-weight: 700;
      white-space: nowrap;
      box-shadow: 0 3px 10px rgba(0,0,0,0.2);
      border: 2px solid transparent;
      pointer-events: auto;
      cursor: pointer;
      transition: transform 0.15s;
    }
    .world-label:hover { transform: translate(-50%, -112%) scale(1.06); }
    .world-label.core { border-color: #0284c7; }
    .world-label.supp { border-color: #f59e0b; background: #fffbeb; }
    .world-label.village { background: rgba(236, 253, 245, 0.95); border-color: #10b981; }
    .world-label.house { font-size: 11px; padding: 3px 8px; }
    .label-sub { display: block; font-size: 10px; color: #475569; font-weight: 600; text-align: center; }

    /* 側邊 / 置中彈窗面板 */
    #panel-overlay {
      position: fixed;
      inset: 0;
      z-index: 30;
      background: rgba(15, 23, 42, 0.45);
      display: none;
      align-items: center;
      justify-content: center;
      padding: 16px;
      backdrop-filter: blur(4px);
    }
    #panel-overlay.open { display: flex; }
    .modal-card {
      width: 100%;
      max-width: 780px;
      max-height: 88vh;
      background: var(--bg-panel);
      border-radius: var(--radius);
      box-shadow: var(--shadow);
      display: flex;
      flex-direction: column;
      overflow: hidden;
      animation: popIn 0.2s ease-out;
    }
    @keyframes popIn { from { transform: scale(0.95); opacity: 0; } to { transform: scale(1); opacity: 1; } }
    .modal-header {
      padding: 16px 20px;
      background: linear-gradient(90deg, #0284c7, #0d9488);
      color: #fff;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .modal-header h2 { font-size: 18px; display: flex; align-items: center; gap: 8px; }
    .close-btn {
      background: rgba(255,255,255,0.2);
      border: none;
      color: #fff;
      width: 32px; height: 32px;
      border-radius: 50%;
      font-size: 18px;
      cursor: pointer;
    }
    .modal-body {
      padding: 18px 20px;
      overflow-y: auto;
      line-height: 1.65;
      color: var(--text-main);
    }

    /* 通用元件 */
    .btn {
      display: inline-flex; align-items: center; justify-content: center; gap: 6px;
      padding: 8px 16px;
      border-radius: 10px;
      border: none;
      font-size: 13px;
      font-weight: 700;
      cursor: pointer;
      background: var(--primary);
      color: #fff;
    }
    .btn-green { background: var(--accent-green); }
    .btn-yellow { background: var(--accent-yellow); color: #1e293b; }
    .btn-outline { background: #fff; color: var(--text-main); border: 1px solid var(--border); }
    .tag {
      display: inline-block;
      background: #e0f2fe;
      color: #0369a1;
      padding: 2px 8px;
      border-radius: 999px;
      font-size: 11px;
      font-weight: 700;
      margin-right: 4px;
    }
    .card-box {
      background: #fff;
      border: 1px solid #e2e8f0;
      border-radius: 12px;
      padding: 14px;
      margin-bottom: 12px;
    }

    /* 刷題選項 */
    .quiz-option {
      display: block;
      width: 100%;
      text-align: left;
      padding: 11px 14px;
      margin: 8px 0;
      border-radius: 10px;
      border: 2px solid #e2e8f0;
      background: #fff;
      cursor: pointer;
      font-size: 14px;
      font-weight: 600;
      transition: all 0.15s;
    }
    .quiz-option:hover:not(:disabled) { border-color: var(--primary); background: #f0f9ff; }
    .quiz-option.correct { border-color: var(--accent-green); background: #ecfdf5; color: #065f46; }
    .quiz-option.wrong { border-color: var(--accent-red); background: #fef2f2; color: #991b1b; }

    /* 翻卡記憶 */
    .flashcard {
      background: linear-gradient(135deg, #fffbeb 0%, #fef3c7 100%);
      border: 2px solid #f59e0b;
      border-radius: 14px;
      padding: 28px 20px;
      text-align: center;
      cursor: pointer;
      margin: 12px 0;
      min-height: 140px;
      display: flex;
      flex-direction: column;
      justify-content: center;
      align-items: center;
    }
    .flashcard-hint { font-size: 11px; color: #92400e; margin-top: 10px; }

    /* 熱力圖與統計格 */
    .grid-2 { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 12px; }
    .heatmap { display: grid; grid-template-columns: repeat(14, 1fr); gap: 4px; margin-top: 8px; }
    .heat-cell { aspect-ratio: 1; border-radius: 4px; background: #e2e8f0; }
    .heat-1 { background: #bae6fd; }
    .heat-2 { background: #38bdf8; }
    .heat-3 { background: #0284c7; }
    .tabs { display: flex; gap: 6px; margin-bottom: 14px; flex-wrap: wrap; }
    .tab-btn {
      padding: 6px 12px; border-radius: 999px; border: 1px solid #cbd5e1;
      background: #f8fafc; font-size: 12px; font-weight: 700; cursor: pointer;
    }
    .tab-btn.active { background: var(--primary); color: #fff; border-color: var(--primary); }
    input[type="text"], textarea {
      width: 100%; padding: 8px 12px; border-radius: 8px;
      border: 1px solid #cbd5e1; font-size: 14px; font-family: inherit;
    }
    details summary { cursor: pointer; font-weight: 700; color: #0369a1; }
  </style>
</head>
<body>

  <!-- Loading 畫面 -->
  <div id="loading-screen">
    <div class="loader-spinner"></div>
    <h1 style="font-size: 24px; margin-bottom: 6px;">🏝️ 3D 藥學島</h1>
    <p id="loading-text" style="font-size: 13px; opacity: 0.9;">正在載入 3D 群島與學習資料庫...</p>
  </div>

  <!-- 3D 畫布與標籤 -->
  <div id="canvas-container"></div>
  <div id="labels-layer"></div>

  <!-- 頂部 HUD -->
  <div id="hud-top">
    <div class="hud-group">
      <button class="hud-btn" onclick="App.goHome()">🏠 群島總覽</button>
      <button class="hud-btn" onclick="App.openProfile()">📚 個人資料庫</button>
      <button class="hud-btn" onclick="App.openSkyboard()">☁️ 共同天板</button>
      <span class="hud-badge">🔥 連續 <span id="stat-streak">1</span> 天</span>
      <span class="hud-badge">⭐ XP <span id="stat-xp">0</span></span>
    </div>
    <div class="hud-group">
      <button class="hud-btn" id="btn-perf" onclick="App.togglePerfMode()">⚡ 畫質：標準</button>
      <button class="hud-btn" id="btn-sound" onclick="App.toggleSound()">🔊 音效：開</button>
    </div>
  </div>

  <!-- 底部 HUD -->
  <div id="hud-bottom">
    <div id="breadcrumb">位置：群島總覽</div>
    <div id="hint-bar">🖱️ 拖曳旋轉 ｜ 滾輪縮放 ｜ 點擊島嶼或房子進入</div>
  </div>

  <!-- 獨立 UI 彈窗層 -->
  <div id="panel-overlay" onclick="if(event.target === this) App.closePanel()">
    <div class="modal-card">
      <div class="modal-header">
        <h2 id="panel-title">標題</h2>
        <button class="close-btn" onclick="App.closePanel()">×</button>
      </div>
      <div class="modal-body" id="panel-body"></div>
    </div>
  </div>

  <!-- Three.js & OrbitControls (CDN) -->
  <script src="https://cdn.jsdelivr.net/npm/three@0.128.0/build/three.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/three@0.128.0/examples/js/controls/OrbitControls.js"></script>

  <script>
    /* =====================================================================
     * 1. 資料層（未來可無痛替換為後端 API / Supabase）
     * ===================================================================== */
    const WORLD_DATA = {
      islands: [
        // 核心七座島嶼（藥學一至七）
        {
          id: 'p1', name: '藥學（一）島', sub: '藥理學與藥物化學 (80題)', category: 'core',
          color: 0x34d399, topColor: 0x6ee7b7, pos: [0, 0, 0],
          villages: [
            { id: 'v-cv', name: '心血管村', pos: [-2.2, 0.9, -1.6] },
            { id: 'v-ans', name: '自律神經村', pos: [2.2, 0.9, -1.6] },
            { id: 'v-cns', name: '中樞神經村', pos: [-2.8, 0.9, 1.2] },
            { id: 'v-abx', name: '抗生素村', pos: [2.8, 0.9, 1.2] },
            { id: 'v-endo', name: '內分泌村', pos: [0, 0.9, 2.5] },
            { id: 'v-onc', name: '抗癌藥村', pos: [0, 0.9, -2.8] },
            { id: 'v-imm', name: '免疫藥村', pos: [-1.4, 0.9, 0.1] },
            { id: 'v-ant', name: '解毒劑村', pos: [1.4, 0.9, 0.1] },
          ]
        },
        {
          id: 'p2', name: '藥學（二）島', sub: '藥物分析與生藥學 (80題)', category: 'core',
          color: 0x2dd4bf, topColor: 0x99f6e4, pos: [14, 0, -7],
          villages: [
            { id: 'v-spec', name: '光譜分析村', pos: [-1.8, 0.9, -1.2] },
            { id: 'v-chrom', name: '層析法村', pos: [1.8, 0.9, -1.2] },
            { id: 'v-tcm', name: '中藥基原村', pos: [-1.5, 0.9, 1.8] },
            { id: 'v-alk', name: '生物鹼村', pos: [1.5, 0.9, 1.8] },
          ]
        },
        {
          id: 'p3', name: '藥學（三）島', sub: '藥劑學與生物藥劑學 (80題)', category: 'core',
          color: 0xfbbf24, topColor: 0xfde68a, pos: [15, 0, 9],
          villages: [
            { id: 'v-dose', name: '固體劑型村', pos: [-1.8, 0.9, -1.2] },
            { id: 'v-sterile', name: '滅菌製劑村', pos: [1.8, 0.9, -1.2] },
            { id: 'v-pk', name: '藥動學村', pos: [0, 0.9, 1.8] },
          ]
        },
        {
          id: 'p4', name: '藥學（四）島', sub: '藥事行政與法規', category: 'core',
          color: 0x60a5fa, topColor: 0xbfdbfe, pos: [0, 0, 16],
          villages: [
            { id: 'v-law1', name: '藥事法村', pos: [-1.7, 0.9, 0] },
            { id: 'v-law2', name: '管制藥品村', pos: [1.7, 0.9, 0] },
            { id: 'v-law3', name: '藥師倫理村', pos: [0, 0.9, 2.0] },
          ]
        },
        {
          id: 'p5', name: '藥學（五）島', sub: '臨床藥學與治療學', category: 'core',
          color: 0xa78bfa, topColor: 0xddd6fe, pos: [-14, 0, 9],
          villages: [
            { id: 'v-cli1', name: '臨床監測村', pos: [-1.6, 0.9, -1] },
            { id: 'v-cli2', name: '交互作用村', pos: [1.6, 0.9, -1] },
            { id: 'v-cli3', name: '特殊族群村', pos: [0, 0.9, 1.8] },
          ]
        },
        {
          id: 'p6', name: '藥學（六）島', sub: '調劑學與臨床藥學實務', category: 'core',
          color: 0xfb7185, topColor: 0xfecdd3, pos: [-14, 0, -7],
          villages: [
            { id: 'v-dis1', name: '處方判讀村', pos: [-1.6, 0.9, 0] },
            { id: 'v-dis2', name: '無菌調劑村', pos: [1.6, 0.9, 0] },
          ]
        },
        {
          id: 'p7', name: '藥學（七）島', sub: '藥物治療學總論與各科整合', category: 'core',
          color: 0x38bdf8, topColor: 0xbae6fd, pos: [0, 0, -15],
          villages: [
            { id: 'v-th1', name: '感染治療村', pos: [-1.6, 0.9, -1] },
            { id: 'v-th2', name: '慢性病整合村', pos: [1.6, 0.9, -1] },
            { id: 'v-th3', name: '急重症用藥村', pos: [0, 0.9, 1.8] },
          ]
        },
        // 補充島嶼
        { id: 's1', name: '國考衝刺島', sub: '考古題模擬考', category: 'supp', color: 0xf59e0b, topColor: 0xfde047, pos: [26, 0, -1], villages: [{ id: 'vs1', name: '衝刺營', pos: [0, 0.9, 0] }] },
        { id: 's2', name: '錯題複習島', sub: '弱點加強區', category: 'supp', color: 0xef4444, topColor: 0xfca5a5, pos: [24, 0, 16], villages: [{ id: 'vs2', name: '訂正小屋', pos: [0, 0.9, 0] }] },
        { id: 's3', name: '每日一題島', sub: '天天保持手感', category: 'supp', color: 0x10b981, topColor: 0x6ee7b7, pos: [10, 0, -23], villages: [{ id: 'vs3', name: '每日挑戰站', pos: [0, 0.9, 0] }] },
        { id: 's4', name: '藥學英語島', sub: '專業單字與字根', category: 'supp', color: 0x6366f1, topColor: 0xa5b4fc, pos: [-12, 0, -23], villages: [{ id: 'vs4', name: '字根村', pos: [0, 0.9, 0] }] },
        { id: 's5', name: '臨床案例島', sub: 'SOAP 實戰演練', category: 'supp', color: 0xec4899, topColor: 0xf9a8d4, pos: [-25, 0, -1], villages: [{ id: 'vs5', name: '病例廣場', pos: [0, 0.9, 0] }] },
        { id: 's6', name: '藥師職涯島', sub: '醫院/社區/藥廠', category: 'supp', color: 0x14b8a6, topColor: 0x5eead4, pos: [-22, 0, 17], villages: [{ id: 'vs6', name: '職涯灯塔', pos: [0, 0.9, 0] }] },
        { id: 's7', name: '休息放鬆島', sub: '番茄鐘與呼吸練習', category: 'supp', color: 0x84cc16, topColor: 0xd9f99d, pos: [0, 0, 26], villages: [{ id: 'vs7', name: '療癒溫泉村', pos: [0, 0.9, 0] }] },
      ],
      questions: [
        {
          id: 'q-cv-1', islandId: 'p1', villageId: 'v-cv',
          stem: '下列哪一種降壓藥最容易引起「乾咳」的副作用？',
          options: ['A. Amlodipine', 'B. Enalapril (ACEI)', 'C. Losartan (ARB)', 'D. Metoprolol'],
          answer: 1,
          explanation: 'ACEI（如 Enalapril）會抑制 Bradykinin 的分解，導致呼吸道刺激而產生乾咳；ARB 則無此問題。',
          tags: ['心血管', 'ACEI', '副作用']
        },
        {
          id: 'q-ans-1', islandId: 'p1', villageId: 'v-ans',
          stem: '下列何者為非選擇性 β 受體拮抗劑（Non-selective beta-blocker）？',
          options: ['A. Atenolol', 'B. Metoprolol', 'C. Propranolol', 'D. Esmolol'],
          answer: 2,
          explanation: 'Propranolol 為非選擇性 β1/β2 阻斷劑，氣喘患者應避免使用。Atenolol/Metoprolol/Esmolol 為 β1 選擇性。',
          tags: ['自律神經', 'Beta-blocker']
        },
        {
          id: 'q-abx-1', islandId: 'p1', villageId: 'v-abx',
          stem: 'Vancomycin 的主要抗菌作用機轉為何？',
          options: ['A. 抑制 30S 核糖體', 'B. 抑制 DNA gyrase', 'C. 結合 D-Ala-D-Ala 抑制細胞壁合成', 'D. 抑制葉酸合成'],
          answer: 2,
          explanation: 'Vancomycin 與肽聚醣前驅物 D-Ala-D-Ala 結合，阻止細胞壁聚合，對 MRSA 有效。',
          tags: ['抗生素', '細胞壁']
        },
        {
          id: 'q-spec-1', islandId: 'p2', villageId: 'v-spec',
          stem: '在紅外線光譜（IR）中，羰基（C=O）的典型吸收波數大約落在哪個範圍？',
          options: ['A. 3200–3600 cm⁻¹', 'B. 2100–2260 cm⁻¹', 'C. 1650–1780 cm⁻¹', 'D. 600–800 cm⁻¹'],
          answer: 2,
          explanation: 'C=O 雙鍵伸縮振動吸收峰非常強烈，通常出現在 1650–1780 cm⁻¹。',
          tags: ['藥分', 'IR光譜']
        },
        {
          id: 'q-pk-1', islandId: 'p3', villageId: 'v-pk',
          stem: '在一次室靜脈注射模式中，若藥物遵循一級排除動力學，其半衰期（t₁/₂）公式為何？',
          options: ['A. 0.693 / k', 'B. k / 0.693', 'C. Vd × k', 'D. CL / Vd'],
          answer: 0,
          explanation: '一級動力學半衰期與初始濃度無關，t₁/₂ = ln(2)/k ≈ 0.693/k。',
          tags: ['藥動學', '半衰期']
        },
        {
          id: 'q-law-1', islandId: 'p4', villageId: 'v-law1',
          stem: '依《藥事法》規定，處方藥未經醫師處方，藥局是否得擅自調劑供應？',
          options: ['A. 得視情況供應', 'B. 不得擅自調劑供應', 'C. 僅限週末供應', 'D. 經藥師簽名即可'],
          answer: 1,
          explanation: '依藥事法規定，處方藥須經醫師處方，藥師始得調劑供應，擅自販售將處以罰鍰。',
          tags: ['法規', '藥事法']
        }
      ],
      notes: [
        {
          id: 'n-cv-1', islandId: 'p1', villageId: 'v-cv',
          title: 'ACEI vs ARB 比較與口訣',
          tags: ['心血管', '必考'],
          mnemonic: '口訣：「PRIL 咳不停（ACEI），SARTAN 不會咳（ARB）」。',
          content: '• ACEI 抑制 Angiotensin I 轉為 II，同時抑制 Bradykinin 分解 → 乾咳、血管神經性水腫。\n• ARB 直接拮抗 AT1 受體 → 不累積 Bradykinin，乾咳率極低。\n• 兩者皆具腎保護作用，但懷孕禁用（致畸胎），且須注意高血鉀。'
        },
        {
          id: 'n-abx-1', islandId: 'p1', villageId: 'v-abx',
          title: '蛋白質合成抑制劑 30S / 50S 速記',
          tags: ['抗生素', '口訣'],
          mnemonic: '口訣：「Buy AT 30, CELL at 50」→ 30S: Aminoglycosides, Tetracyclines。',
          content: '• 30S 亞基：Aminoglycosides（殺菌）、Tetracyclines（抑菌）。\n• 50S 亞基：Chloramphenicol、Erythromycin（Macrolides）、Clindamycin、Linezolid。'
        },
        {
          id: 'n-pk-1', islandId: 'p3', villageId: 'v-pk',
          title: '生藥與藥動學常用常數整理',
          tags: ['藥動學', '計算'],
          mnemonic: '口訣：「CL = k × Vd」，半衰期 4~5 次達穩定濃度（Css）。',
          content: '• 1 個 t₁/₂：50% Css\n• 2 個 t₁/₂：75% Css\n• 3.3 個 t₁/₂：90% Css\n• 4.3 個 t₁/₂：95% Css\n• 5 個 t₁/₂：97% Css'
        }
      ],
      keypoints: [
        { id: 'kp-1', islandId: 'p1', front: 'ACEI 為何會乾咳？', back: '因為抑制 Bradykinin 分解，造成呼吸道累積刺激。' },
        { id: 'kp-2', islandId: 'p1', front: 'Atropine 過量中毒表現？', back: '散瞳、口乾、皮膚潮紅發熱、排尿困難、譫妄（熱如兔子、紅如甜菜、乾如骨頭）。' },
        { id: 'kp-3', islandId: 'p2', front: 'HPLC 中「逆相層析（RP-HPLC）」的固定相與動相？', back: '固定相為非極性（如 C18），動相為極性（如水/甲醇/乙腈）。' },
        { id: 'kp-4', islandId: 'p3', front: '一級動力學達到 90% 穩定血中濃度需要幾個半衰期？', back: '約 3.3 個半衰期（3.32 × t₁/₂）。' },
      ],
      skyboard: {
        announcements: [
          { title: '歡迎來到 3D 藥學島 v1.0！', date: '2026-12-27', text: '全站免費開放，所有學習進度會自動保存在本機瀏覽器。' },
          { title: '國考衝刺提醒', date: '2026-12-25', text: '建議每天先刷「每日一題」，再回到錯題本加強弱點科目。' }
        ],
        leaderboard: [
          { name: '藥學小霸王', xp: 1420, badge: '🥇' },
          { name: '藥理達人 Lin', xp: 1180, badge: '🥈' },
          { name: '國考必勝 Wang', xp: 960, badge: '🥉' },
        ]
      }
    };

    /* =====================================================================
     * 2. 本機資料庫模組 (localStorage) + 音效模組
     * ===================================================================== */
    const STORAGE_KEY = 'pharmacy_island_3d_db_v1';
    const DB = {
      data: {
        xp: 0,
        streak: 1,
        lastActiveDate: new Date().toISOString().slice(0, 10),
        stats: {},          // { islandId: { attempted: 0, correct: 0 } }
        wrongIds: [],       // 錯題 ID
        favoriteNotes: [],  // 收藏筆記 ID
        activityLog: {},    // { 'YYYY-MM-DD': count }
        myNotes: []         // 個人自訂重點
      },
      load() {
        try {
          const raw = localStorage.getItem(STORAGE_KEY);
          if (raw) Object.assign(this.data, JSON.parse(raw));
        } catch (e) { console.warn('無法讀取 localStorage', e); }
        this.recordActivity(0);
      },
      save() {
        try { localStorage.setItem(STORAGE_KEY, JSON.stringify(this.data)); } catch (e) {}
        App.refreshHUD();
      },
      recordAnswer(q, isCorrect) {
        if (!this.data.stats[q.islandId]) this.data.stats[q.islandId] = { attempted: 0, correct: 0 };
        this.data.stats[q.islandId].attempted++;
        if (isCorrect) {
          this.data.stats[q.islandId].correct++;
          this.data.xp += 15;
          this.data.wrongIds = this.data.wrongIds.filter(id => id !== q.id);
        } else {
          this.data.xp += 5;
          if (!this.data.wrongIds.includes(q.id)) this.data.wrongIds.push(q.id);
        }
        this.recordActivity(1);
        this.save();
      },
      recordActivity(delta) {
        const today = new Date().toISOString().slice(0, 10);
        this.data.activityLog[today] = (this.data.activityLog[today] || 0) + delta;
        if (this.data.lastActiveDate !== today) {
          this.data.streak++;
          this.data.lastActiveDate = today;
        }
      },
      toggleFavNote(noteId) {
        const idx = this.data.favoriteNotes.indexOf(noteId);
        if (idx >= 0) this.data.favoriteNotes.splice(idx, 1);
        else this.data.favoriteNotes.push(noteId);
        this.save();
      }
    };

    const Sound = {
      enabled: true,
      ctx: null,
      play(type) {
        if (!this.enabled) return;
        try {
          if (!this.ctx) this.ctx = new (window.AudioContext || window.webkitAudioContext)();
          const osc = this.ctx.createOscillator();
          const gain = this.ctx.createGain();
          osc.connect(gain); gain.connect(this.ctx.destination);
          if (type === 'click') { osc.frequency.value = 520; gain.gain.value = 0.05; osc.start(); osc.stop(this.ctx.currentTime + 0.06); }
          if (type === 'ok') { osc.frequency.value = 660; gain.gain.value = 0.08; osc.start(); osc.frequency.setValueAtTime(880, this.ctx.currentTime + 0.08); osc.stop(this.ctx.currentTime + 0.2); }
          if (type === 'err') { osc.type = 'sawtooth'; osc.frequency.value = 200; gain.gain.value = 0.05; osc.start(); osc.stop(this.ctx.currentTime + 0.18); }
        } catch (e) {}
      }
    };

    /* =====================================================================
     * 3. 3D 場景模組 (Three.js + Low-Poly + InstancedMesh)
     * ===================================================================== */
    const Scene3D = {
      scene: null, camera: null, renderer: null, controls: null,
      raycaster: new THREE.Raycaster(), mouse: new THREE.Vector2(),
      clickableMeshes: [], labelItems: [],
      targetCamPos: new THREE.Vector3(0, 26, 38),
      targetLookAt: new THREE.Vector3(0, 0, 0),
      isTransitioning: false,
      lowPerf: window.innerWidth < 768,
      ocean: null,
      clouds: [],

      init() {
        const container = document.getElementById('canvas-container');
        this.scene = new THREE.Scene();
        this.scene.background = new THREE.Color(0x87ceeb);
        this.scene.fog = new THREE.FogExp2(0x87ceeb, 0.011);

        this.camera = new THREE.PerspectiveCamera(48, window.innerWidth / window.innerHeight, 0.5, 250);
        this.camera.position.copy(this.targetCamPos);

        this.renderer = new THREE.WebGLRenderer({ antialias: !this.lowPerf, powerPreference: 'high-performance' });
        this.renderer.setSize(window.innerWidth, window.innerHeight);
        this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, this.lowPerf ? 1 : 1.75));
        container.appendChild(this.renderer.domElement);

        this.controls = new THREE.OrbitControls(this.camera, this.renderer.domElement);
        this.controls.enableDamping = true;
        this.controls.dampingFactor = 0.07;
        this.controls.maxPolarAngle = Math.PI / 2.15;
        this.controls.minDistance = 6;
        this.controls.maxDistance = 85;
        this.controls.addEventListener('start', () => { this.isTransitioning = false; });

        this.addLights();
        this.addOceanAndClouds();
        this.buildIslandsAndBridges();
        this.bindEvents();
        this.animate();
      },

      addLights() {
        const hemi = new THREE.HemisphereLight(0xffffff, 0x0ea5e9, 0.9);
        this.scene.add(hemi);
        const dir = new THREE.DirectionalLight(0xfffbeb, 0.95);
        dir.position.set(25, 45, 20);
        this.scene.add(dir);
      },

      addOceanAndClouds() {
        const oceanGeo = new THREE.CircleGeometry(140, 48);
        const oceanMat = new THREE.MeshStandardMaterial({
          color: 0x0284c7, roughness: 0.28, metalness: 0.1, flatShading: true
        });
        this.ocean = new THREE.Mesh(oceanGeo, oceanMat);
        this.ocean.rotation.x = -Math.PI / 2;
        this.ocean.position.y = -0.6;
        this.scene.add(this.ocean);

        // 漂浮白雲
        const cloudMat = new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.8 });
        for (let i = 0; i < 14; i++) {
          const g = new THREE.Group();
          for (let j = 0; j < 3; j++) {
            const m = new THREE.Mesh(new THREE.DodecahedronGeometry(1.4 + Math.random() * 1.2, 0), cloudMat);
            m.position.set((j - 1) * 1.6, Math.random() * 0.4, (Math.random() - 0.5));
            g.add(m);
          }
          g.position.set((Math.random() - 0.5) * 90, 14 + Math.random() * 8, (Math.random() - 0.5) * 80);
          this.scene.add(g);
          this.clouds.push(g);
        }
      },

      buildIslandsAndBridges() {
        const labelsLayer = document.getElementById('labels-layer');
        const treePositions = [];

        WORLD_DATA.islands.forEach(isl => {
          const group = new THREE.Group();
          group.position.set(isl.pos[0], isl.pos[1], isl.pos[2]);

          // 六角形島嶼主體
          const radius = isl.category === 'core' ? 5.2 : 3.2;
          const baseGeo = new THREE.CylinderGeometry(radius, radius * 0.82, 1.8, 6);
          const baseMat = new THREE.MeshStandardMaterial({ color: 0xd6a979, flatShading: true });
          const baseMesh = new THREE.Mesh(baseGeo, baseMat);
          baseMesh.position.y = -0.1;
          group.add(baseMesh);

          const topGeo = new THREE.CylinderGeometry(radius * 0.96, radius * 0.98, 0.4, 6);
          const topMat = new THREE.MeshStandardMaterial({ color: isl.topColor, flatShading: true });
          const topMesh = new THREE.Mesh(topGeo, topMat);
          topMesh.position.y = 0.8;
          topMesh.userData = { type: 'island', id: isl.id, name: isl.name };
          group.add(topMesh);
          this.clickableMeshes.push(topMesh);

          // 島嶼文字標籤
          this.createLabel(labelsLayer, isl.name, isl.category === 'core' ? isl.sub : '補充島',
            `world-label ${isl.category}`,
            new THREE.Vector3(isl.pos[0], 3.2, isl.pos[2]),
            () => App.focusIsland(isl.id)
          );

          // 建立村莊與三種房子（筆記房=書本、刷題房=題庫、重點房=燈塔）
          isl.villages.forEach(v => {
            const vPos = new THREE.Vector3(v.pos[0], v.pos[1], v.pos[2]);
            // 村莊小平台
            const pad = new THREE.Mesh(
              new THREE.CylinderGeometry(0.95, 1.0, 0.12, 6),
              new THREE.MeshStandardMaterial({ color: 0xfef3c7, flatShading: true })
            );
            pad.position.set(vPos.x, 1.02, vPos.z);
            group.add(pad);

            // 1. 筆記房 (書本造型)
            const noteHouse = new THREE.Mesh(
              new THREE.BoxGeometry(0.55, 0.7, 0.42),
              new THREE.MeshStandardMaterial({ color: 0x3b82f6, flatShading: true })
            );
            noteHouse.position.set(vPos.x - 0.55, 1.4, vPos.z + 0.25);
            noteHouse.userData = { type: 'house', houseType: 'notes', islandId: isl.id, villageId: v.id, name: `${v.name}-筆記房` };
            group.add(noteHouse);
            this.clickableMeshes.push(noteHouse);

            // 2. 刷題房 (方塊題庫造型)
            const quizHouse = new THREE.Mesh(
              new THREE.BoxGeometry(0.6, 0.55, 0.6),
              new THREE.MeshStandardMaterial({ color: 0x10b981, flatShading: true })
            );
            quizHouse.position.set(vPos.x, 1.35, vPos.z - 0.4);
            quizHouse.userData = { type: 'house', houseType: 'quiz', islandId: isl.id, villageId: v.id, name: `${v.name}-刷題房` };
            group.add(quizHouse);
            this.clickableMeshes.push(quizHouse);

            // 3. 重點房 (燈塔造型)
            const kpHouse = new THREE.Mesh(
              new THREE.ConeGeometry(0.32, 0.95, 6),
              new THREE.MeshStandardMaterial({ color: 0xf59e0b, flatShading: true })
            );
            kpHouse.position.set(vPos.x + 0.55, 1.5, vPos.z + 0.25);
            kpHouse.userData = { type: 'house', houseType: 'keypoints', islandId: isl.id, villageId: v.id, name: `${v.name}-重點房` };
            group.add(kpHouse);
            this.clickableMeshes.push(kpHouse);

            // 收集樹木座標給 InstancedMesh
            treePositions.push(new THREE.Vector3(isl.pos[0] + vPos.x + 1.0, 1.35, isl.pos[2] + vPos.z - 0.7));

            // 村莊標籤
            this.createLabel(labelsLayer, v.name, '點此選房子', 'world-label village',
              new THREE.Vector3(isl.pos[0] + vPos.x, 2.3, isl.pos[2] + vPos.z),
              () => App.openVillageMenu(isl.id, v.id)
            );
          });

          this.scene.add(group);
        });

        // 連接橋樑 (核心七島往中心藥理島)
        const bridgeMat = new THREE.MeshStandardMaterial({ color: 0xfde68a, flatShading: true });
        for (let i = 1; i <= 6; i++) {
          const pA = WORLD_DATA.islands[0].pos;
          const pB = WORLD_DATA.islands[i].pos;
          const len = Math.hypot(pB[0] - pA[0], pB[2] - pA[2]) - 8;
          const bridge = new THREE.Mesh(new THREE.BoxGeometry(0.8, 0.18, Math.max(len, 2)), bridgeMat);
          bridge.position.set((pA[0] + pB[0]) / 2, 0.1, (pA[2] + pB[2]) / 2);
          bridge.lookAt(pB[0], 0.1, pB[2]);
          this.scene.add(bridge);
        }

        // InstancedMesh 批次渲染低多邊形樹木（效能優化）
        const treeGeo = new THREE.ConeGeometry(0.32, 0.9, 5);
        const treeMat = new THREE.MeshStandardMaterial({ color: 0x059669, flatShading: true });
        const instancedTrees = new THREE.InstancedMesh(treeGeo, treeMat, treePositions.length);
        const dummy = new THREE.Object3D();
        treePositions.forEach((p, idx) => {
          dummy.position.copy(p);
          dummy.scale.setScalar(0.85 + Math.random() * 0.4);
          dummy.updateMatrix();
          instancedTrees.setMatrixAt(idx, dummy.matrix);
        });
        this.scene.add(instancedTrees);
      },

      createLabel(parent, title, sub, className, worldPos, onClick) {
        const el = document.createElement('div');
        el.className = className;
        el.innerHTML = `${title}${sub ? `<span class="label-sub">${sub}</span>` : ''}`;
        el.addEventListener('click', (e) => { e.stopPropagation(); Sound.play('click'); onClick(); });
        parent.appendChild(el);
        this.labelItems.push({ el, pos: worldPos, isVillage: className.includes('village') });
      },

      focusTarget(camPos, lookAt) {
        this.targetCamPos.set(camPos[0], camPos[1], camPos[2]);
        this.targetLookAt.set(lookAt[0], lookAt[1], lookAt[2]);
        this.isTransitioning = true;
      },

      bindEvents() {
        window.addEventListener('resize', () => {
          this.camera.aspect = window.innerWidth / window.innerHeight;
          this.camera.updateProjectionMatrix();
          this.renderer.setSize(window.innerWidth, window.innerHeight);
        });

        let downPos = { x: 0, y: 0 };
        this.renderer.domElement.addEventListener('pointerdown', (e) => { downPos = { x: e.clientX, y: e.clientY }; });
        this.renderer.domElement.addEventListener('pointerup', (e) => {
          if (Math.hypot(e.clientX - downPos.x, e.clientY - downPos.y) > 6) return;
          const rect = this.renderer.domElement.getBoundingClientRect();
          this.mouse.x = ((e.clientX - rect.left) / rect.width) * 2 - 1;
          this.mouse.y = -((e.clientY - rect.top) / rect.height) * 2 + 1;
          this.raycaster.setFromCamera(this.mouse, this.camera);
          const hits = this.raycaster.intersectObjects(this.clickableMeshes);
          if (hits.length > 0) {
            const d = hits[0].object.userData;
            Sound.play('click');
            if (d.type === 'island') App.focusIsland(d.id);
            if (d.type === 'house') App.openHouse(d.houseType, d.islandId, d.villageId);
          }
        });
      },

      updateLabels() {
        const w = window.innerWidth, h = window.innerHeight;
        const camDist = this.camera.position.length();
        this.labelItems.forEach(item => {
          // 依距離控制村莊標籤顯示 (LOD 概念)
          if (item.isVillage && this.camera.position.distanceTo(item.pos) > 22) {
            item.el.style.display = 'none';
            return;
          }
          const proj = item.pos.clone().project(this.camera);
          if (proj.z > 1) { item.el.style.display = 'none'; return; }
          item.el.style.display = 'block';
          item.el.style.left = `${(proj.x * 0.5 + 0.5) * w}px`;
          item.el.style.top = `${(-proj.y * 0.5 + 0.5) * h}px`;
        });
      },

      animate() {
        requestAnimationFrame(() => this.animate());
        if (this.isTransitioning) {
          this.camera.position.lerp(this.targetCamPos, 0.08);
          this.controls.target.lerp(this.targetLookAt, 0.08);
          if (this.camera.position.distanceTo(this.targetCamPos) < 0.15) this.isTransitioning = false;
        }
        this.controls.update();
        if (!this.lowPerf) {
          this.clouds.forEach((c, i) => { c.position.x += 0.008 + (i % 3) * 0.003; if (c.position.x > 50) c.position.x = -50; });
        }
        this.renderer.render(this.scene, this.camera);
        this.updateLabels();
      }
    };

    /* =====================================================================
     * 4. 應用邏輯與獨立 UI 層
     * ===================================================================== */
    const App = {
      currentQuizIdx: 0,
      currentQuizList: [],
      kpFlipped: false,

      init() {
        DB.load();
        Scene3D.init();
        this.refreshHUD();
        setTimeout(() => {
          const ld = document.getElementById('loading-screen');
          ld.style.opacity = '0';
          setTimeout(() => ld.remove(), 450);
        }, 450);
      },

      refreshHUD() {
        document.getElementById('stat-streak').textContent = DB.data.streak;
        document.getElementById('stat-xp').textContent = DB.data.xp;
        document.getElementById('btn-perf').textContent = Scene3D.lowPerf ? '⚡ 畫質：省電' : '⚡ 畫質：標準';
        document.getElementById('btn-sound').textContent = Sound.enabled ? '🔊 音效：開' : '🔇 音效：關';
      },

      togglePerfMode() {
        Scene3D.lowPerf = !Scene3D.lowPerf;
        Scene3D.renderer.setPixelRatio(Math.min(window.devicePixelRatio, Scene3D.lowPerf ? 1 : 1.75));
        this.refreshHUD();
      },

      toggleSound() { Sound.enabled = !Sound.enabled; this.refreshHUD(); },

      goHome() {
        Sound.play('click');
        Scene3D.focusTarget([0, 26, 38], [0, 0, 0]);
        document.getElementById('breadcrumb').textContent = '位置：群島總覽';
        this.closePanel();
      },

      focusIsland(islandId) {
        const isl = WORLD_DATA.islands.find(i => i.id === islandId);
        if (!isl) return;
        Scene3D.focusTarget([isl.pos[0], 10, isl.pos[2] + 11], [isl.pos[0], 0.8, isl.pos[2]]);
        document.getElementById('breadcrumb').textContent = `位置：群島總覽 / ${isl.name}`;
      },

      openVillageMenu(islandId, villageId) {
        const isl = WORLD_DATA.islands.find(i => i.id === islandId);
        const v = isl?.villages.find(x => x.id === villageId);
        if (!isl || !v) return;
        document.getElementById('breadcrumb').textContent = `位置：${isl.name} / ${v.name}`;
        this.openPanel(`🏘️ ${v.name}`, `
          <p style="margin-bottom:14px;color:#475569;">所屬科目：<b>${isl.name}</b>（${isl.sub}）。請選擇要進入的建築：</p>
          <div class="grid-2">
            <div class="card-box" style="text-align:center;">
              <div style="font-size:32px;">📘</div>
              <h3>筆記房</h3>
              <p style="font-size:12px;color:#64748b;margin:6px 0 12px;">結構化筆記、口訣與搜尋</p>
              <button class="btn" onclick="App.openHouse('notes','${islandId}','${villageId}')">進入筆記房</button>
            </div>
            <div class="card-box" style="text-align:center;">
              <div style="font-size:32px;">📝</div>
              <h3>刷題房</h3>
              <p style="font-size:12px;color:#64748b;margin:6px 0 12px;">即時回饋、解析與錯題收錄</p>
              <button class="btn btn-green" onclick="App.openHouse('quiz','${islandId}','${villageId}')">進入刷題房</button>
            </div>
            <div class="card-box" style="text-align:center;">
              <div style="font-size:32px;">🗼</div>
              <h3>重點房</h3>
              <p style="font-size:12px;color:#64748b;margin:6px 0 12px;">高頻考點翻卡記憶</p>
              <button class="btn btn-yellow" onclick="App.openHouse('keypoints','${islandId}','${villageId}')">進入重點房</button>
            </div>
          </div>
        `);
      },

      openHouse(type, islandId, villageId) {
        if (type === 'quiz') {
          let list = WORLD_DATA.questions.filter(q => q.villageId === villageId);
          if (!list.length) list = WORLD_DATA.questions.filter(q => q.islandId === islandId);
          if (!list.length) list = WORLD_DATA.questions;
          this.currentQuizList = list;
          this.currentQuizIdx = 0;
          this.renderQuizPanel();
        } else if (type === 'notes') {
          this.renderNotesPanel(islandId);
        } else if (type === 'keypoints') {
          this.renderKeyPointsPanel(islandId);
        }
      },

      renderQuizPanel(selectedIdx = null) {
        const q = this.currentQuizList[this.currentQuizIdx];
        if (!q) return;
        const optsHtml = q.options.map((opt, idx) => {
          let cls = 'quiz-option';
          if (selectedIdx !== null) {
            if (idx === q.answer) cls += ' correct';
            else if (idx === selectedIdx) cls += ' wrong';
          }
          return `<button class="${cls}" ${selectedIdx !== null ? 'disabled' : ''} onclick="App.answerQuiz(${idx})">${opt}</button>`;
        }).join('');

        const feedback = selectedIdx !== null ? `
          <div class="card-box" style="background:${selectedIdx === q.answer ? '#ecfdf5' : '#fef2f2'};margin-top:12px;">
            <b>${selectedIdx === q.answer ? '✅ 答對了！XP +15' : '❌ 答錯了，已自動加入錯題本！XP +5'}</b>
            <p style="margin-top:6px;font-size:13px;"><b>解析：</b>${q.explanation}</p>
            <button class="btn" style="margin-top:10px;" onclick="App.nextQuiz()">下一題 →</button>
          </div>` : '';

        this.openPanel(`📝 刷題房 (${this.currentQuizIdx + 1}/${this.currentQuizList.length})`, `
          <div style="margin-bottom:8px;">${q.tags.map(t => `<span class="tag">#${t}</span>`).join('')}</div>
          <div class="card-box">
            <h3 style="font-size:16px;margin-bottom:12px;">${q.stem}</h3>
            ${optsHtml}
          </div>
          ${feedback}
        `);
      },

      answerQuiz(idx) {
        const q = this.currentQuizList[this.currentQuizIdx];
        const isOk = idx === q.answer;
        Sound.play(isOk ? 'ok' : 'err');
        DB.recordAnswer(q, isOk);
        this.renderQuizPanel(idx);
      },

      nextQuiz() {
        this.currentQuizIdx = (this.currentQuizIdx + 1) % this.currentQuizList.length;
        this.renderQuizPanel();
      },

      renderNotesPanel(islandId, keyword = '') {
        let list = WORLD_DATA.notes.filter(n => !keyword || (n.title + n.content).includes(keyword));
        const cards = list.map(n => {
          const isFav = DB.data.favoriteNotes.includes(n.id);
          return `
            <div class="card-box">
              <div style="display:flex;justify-content:space-between;align-items:center;">
                <h3>${n.title}</h3>
                <button class="btn btn-outline" onclick="DB.toggleFavNote('${n.id}');App.renderNotesPanel('${islandId}','${keyword}')">${isFav ? '⭐ 已收藏' : '☆ 收藏'}</button>
              </div>
              <div style="margin:6px 0;">${n.tags.map(t => `<span class="tag">${t}</span>`).join('')}</div>
              <div style="background:#fef9c3;padding:8px 10px;border-radius:8px;font-size:13px;margin:8px 0;"><b>💡 ${n.mnemonic}</b></div>
              <details open><summary>展開結構化重點</summary><pre style="white-space:pre-wrap;font-family:inherit;font-size:13px;margin-top:6px;">${n.content}</pre></details>
            </div>`;
        }).join('');
        this.openPanel('📘 筆記房', `
          <input type="text" placeholder="搜尋筆記關鍵字..." value="${keyword}" oninput="App.renderNotesPanel('${islandId}', this.value)" style="margin-bottom:12px;" />
          ${cards || '<p>找不到符合的筆記。</p>'}
        `);
      },

      renderKeyPointsPanel(islandId, idx = 0) {
        const list = WORLD_DATA.keypoints;
        const kp = list[idx % list.length];
        this.kpFlipped = false;
        this.openPanel(`🗼 重點房・翻卡記憶 (${(idx % list.length) + 1}/${list.length})`, `
          <div class="flashcard" onclick="this.querySelector('#kp-text').textContent = (App.kpFlipped = !App.kpFlipped) ? '${kp.back}' : '${kp.front}'">
            <div id="kp-text" style="font-size:18px;font-weight:700;">${kp.front}</div>
            <div class="flashcard-hint">（點擊卡片翻面看解答）</div>
          </div>
          <div style="display:flex;gap:8px;justify-content:center;">
            <button class="btn btn-outline" onclick="App.renderKeyPointsPanel('${islandId}', ${idx - 1 + list.length})">← 上一張</button>
            <button class="btn btn-yellow" onclick="App.renderKeyPointsPanel('${islandId}', ${idx + 1})">下一張 →</button>
          </div>
        `);
      },

      openProfile() {
        const wrongList = WORLD_DATA.questions.filter(q => DB.data.wrongIds.includes(q.id));
        const heatCells = Array.from({ length: 28 }, (_, i) => {
          const d = new Date(); d.setDate(d.getDate() - (27 - i));
          const cnt = DB.data.activityLog[d.toISOString().slice(0, 10)] || 0;
          const lv = cnt >= 5 ? 'heat-3' : cnt >= 2 ? 'heat-2' : cnt >= 1 ? 'heat-1' : '';
          return `<div class="heat-cell ${lv}" title="${d.toISOString().slice(0,10)}: ${cnt}題"></div>`;
        }).join('');

        this.openPanel('📚 個人資料庫', `
          <div class="grid-2">
            <div class="card-box"><b>🔥 連續學習</b><div style="font-size:24px;font-weight:800;color:#0284c7;">${DB.data.streak} 天</div></div>
            <div class="card-box"><b>⭐ 累積經驗</b><div style="font-size:24px;font-weight:800;color:#10b981;">${DB.data.xp} XP</div></div>
            <div class="card-box"><b>❌ 待複習錯題</b><div style="font-size:24px;font-weight:800;color:#ef4444;">${wrongList.length} 題</div></div>
          </div>
          <div class="card-box">
            <h3>📅 近 28 天學習熱力圖</h3>
            <div class="heatmap">${heatCells}</div>
          </div>
          <div class="card-box">
            <h3>❌ 錯題本</h3>
            ${wrongList.length ? wrongList.map(q => `<div style="padding:6px 0;border-bottom:1px solid #f1f5f9;">${q.stem}</div>`).join('') : '<p style="color:#64748b;font-size:13px;">目前沒有錯題，繼續保持！</p>'}
            ${wrongList.length ? `<button class="btn btn-green" style="margin-top:10px;" onclick="App.currentQuizList=WORLD_DATA.questions.filter(q=>DB.data.wrongIds.includes(q.id));App.currentQuizIdx=0;App.renderQuizPanel()">一鍵重刷錯題</button>` : ''}
          </div>
        `);
      },

      openSkyboard() {
        const ann = WORLD_DATA.skyboard.announcements.map(a => `<div class="card-box"><b>📢 ${a.title}</b> <span style="font-size:11px;color:#64748b;">${a.date}</span><p style="font-size:13px;margin-top:4px;">${a.text}</p></div>`).join('');
        const rank = WORLD_DATA.skyboard.leaderboard.map(r => `<div style="display:flex;justify-content:space-between;padding:8px 0;border-bottom:1px solid #f1f5f9;"><span>${r.badge} ${r.name}</span><b>${r.xp} XP</b></div>`).join('');
        this.openPanel('☁️ 共同天板（本機模擬）', `
          <div class="card-box" style="background:#f0f9ff;">
            <h3>🎯 今日每日一題</h3>
            <p style="font-size:13px;margin:6px 0;">${WORLD_DATA.questions[0].stem}</p>
            <button class="btn" onclick="App.currentQuizList=[WORLD_DATA.questions[0]];App.currentQuizIdx=0;App.renderQuizPanel()">立即作答</button>
          </div>
          <h3 style="margin:12px 0 6px;">📢 全站公告</h3>${ann}
          <div class="card-box"><h3>🏆 學習排行榜</h3>${rank}</div>
        `);
      },

      openPanel(title, html) {
        document.getElementById('panel-title').textContent = title;
        document.getElementById('panel-body').innerHTML = html;
        document.getElementById('panel-overlay').classList.add('open');
      },
      closePanel() { document.getElementById('panel-overlay').classList.remove('open'); }
    };

    window.addEventListener('DOMContentLoaded', () => App.init());
  </script>
</body>
</html>
