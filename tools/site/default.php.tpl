<?php
// ── DB Config ─────────────────────────────────────────────────────────────────
define('DB_HOST', 'localhost');
define('DB_NAME', 'flux_ide');
define('DB_USER', 'flux_ide');
define('DB_PASS', '@@DB_PASS@@');

define('SHARE_ID_CHARS', 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-');
define('SHARE_ID_LEN',   16);
define('EXPIRE_DAYS',    30);
define('MAX_CODE_BYTES', 65536);
 
function db(): PDO {
    static $pdo = null;
    if ($pdo === null) {
        $pdo = new PDO(
            'mysql:host=' . DB_HOST . ';dbname=' . DB_NAME . ';charset=utf8mb4',
            DB_USER, DB_PASS,
            [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES   => false,
            ]
        );
    }
    return $pdo;
}
 
function generate_share_id(): string {
    $chars  = SHARE_ID_CHARS;
    $len    = strlen($chars);
    $result = '';
    for ($i = 0; $i < SHARE_ID_LEN; $i++) {
        $result .= $chars[random_int(0, $len - 1)];
    }
    return $result;
}
 
function json_response(int $status, array $data): void {
    http_response_code($status);
    header('Content-Type: application/json');
    echo json_encode($data);
    exit;
}
 
function validate_share_id(string $id): bool {
    return (bool) preg_match('/^[a-zA-Z0-9_\-]{16}$/', $id);
}
 
if (random_int(1, 100) === 1) {
    try {
        db()->exec("DELETE FROM programs WHERE expires_at < NOW()");
    } catch (Exception $e) {}
}
 
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_GET['action'] ?? '') === 'share') {
    header('Content-Type: application/json');
 
    $body = file_get_contents('php://input');
    if (strlen($body) > MAX_CODE_BYTES * 2) {
        json_response(413, ['error' => 'Payload too large.']);
    }
 
    $data = json_decode($body, true);
    if (!isset($data['code_b64']) || !is_string($data['code_b64'])) {
        json_response(400, ['error' => 'Missing code_b64.']);
    }
 
    $code_b64 = $data['code_b64'];
 
    if (base64_decode($code_b64, true) === false) {
        json_response(400, ['error' => 'Invalid base64.']);
    }
 
    if (strlen($code_b64) > MAX_CODE_BYTES * 2) {
        json_response(413, ['error' => 'Code too large to share (max 64 KB).']);
    }
 
    $share_id  = generate_share_id();
    $expires   = date('Y-m-d H:i:s', strtotime('+' . EXPIRE_DAYS . ' days'));
    $attempts  = 0;
 
    while ($attempts < 5) {
        try {
            $stmt = db()->prepare(
                'INSERT INTO programs (share_id, code_b64, expires_at) VALUES (?, ?, ?)'
            );
            $stmt->execute([$share_id, $code_b64, $expires]);
            break;
        } catch (PDOException $e) {
            if ($e->getCode() === '23000') {
                $share_id = generate_share_id();
                $attempts++;
            } else {
                json_response(500, ['error' => 'Database error.']);
            }
        }
    }
 
    json_response(200, [
        'share_id'   => $share_id,
        'expires_in' => EXPIRE_DAYS . ' days',
    ]);
}
 
$shared_code = '';
$share_error = '';
$current_share_id = '';
 
if (isset($_GET['share'])) {
    $id = $_GET['share'];
    if (!validate_share_id($id)) {
        $share_error = 'Invalid share link.';
    } else {
        try {
            $stmt = db()->prepare(
                'SELECT code_b64 FROM programs WHERE share_id = ? AND expires_at > NOW() LIMIT 1'
            );
            $stmt->execute([$id]);
            $row = $stmt->fetch();
            if ($row) {
                $shared_code      = $row['code_b64'];
                $current_share_id = $id;
            } else {
                $share_error = 'This share link has expired or does not exist.';
            }
        } catch (Exception $e) {
            $share_error = 'Could not load shared code.';
        }
    }
}
 
$js_shared_code     = $shared_code     ? json_encode($shared_code)      : 'null';
$js_share_error     = $share_error     ? json_encode($share_error)      : 'null';
$js_current_share   = $current_share_id ? json_encode($current_share_id) : 'null';
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<title>IDEKA - Online Compiler</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="icon" type="image/x-icon" href="/favicon.ico">
<meta name="keywords" content="IDEKA, IDEKA programming language, systems programming language, compiled language, LLVM, low level programming, native code, stack allocated, systems programming, IDEKALang, IDEKA compiler, fxc, open source language, inline assembly, FFI, C alternative, fast compiled language, new programming language, IDEKASPL, Karac, Karac Thweatt, online compiler, IDEKA online compiler, online ide">
<meta name="description" content="IDEKA is a new general purpose systems language designed to be powerful and easy to write. Try the online compiler!">
<meta property="og:title" content="IDEKA Online Compiler">
<meta property="og:description" content="IDEKA is a new general purpose systems language designed to be powerful and easy to write. Try the online compiler!">
<meta property="og:url" content="https://IDEKAspl.org">
<meta property="og:type" content="website">
<link href="https://fonts.googleapis.com/css2?family=Space+Mono:ital,wght@0,400;0,700;1,400&family=DM+Sans:wght@300;400;500;600&family=Syne:wght@700;800&display=swap" rel="stylesheet">
<script async src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-pub-7466079470959273"
     crossorigin="anonymous"></script>
 
<style>
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
 
:root {
    --bg:        #050608;
    --panel:     #080a0f;
    --border:    #0f1520;
    --border-lit:#1a2235;
    --accent:    #00aaff;
    --accent2:   #00aaff;
    --danger:    #e05252;
    --success:   #52c97e;
    --text:      #c8d4e8;
    --text-dim:  #5a6880;
    --text-mute: #2a3445;
    --mono:      'Share Tech Mono', monospace;
    --sans:      'Barlow', sans-serif;
    --radius:    3px;
    --header-h:  48px;
    --ad-bar-h:  116px;
    --tab-h:     38px;
    --footer-h:  26px;
}
 
html, body {
    height: 100%;
    height: 100dvh;
    overflow: hidden;
    background: var(--bg);
    color: var(--text);
    font-family: var(--sans);
    font-size: 14px;
    line-height: 1.5;
    -webkit-text-size-adjust: 100%;
}
 
body::before {
    content: '';
    pointer-events: none;
    position: fixed;
    inset: 0;
    z-index: 9999;
    background: repeating-linear-gradient(
        0deg, transparent, transparent 2px,
        rgba(0,0,0,0.03) 2px, rgba(0,0,0,0.03) 4px
    );
}
 
#app {
    display: grid;
    grid-template-rows: var(--header-h) var(--ad-bar-h) 1fr var(--footer-h);
    height: 100dvh;
    max-height: 100dvh;
}
 
header {
    display: flex;
    align-items: center;
    padding: 0 12px;
    gap: 8px;
    border-bottom: 1px solid var(--border);
    background: var(--panel);
    position: relative;
    z-index: 20;
    min-width: 0;
}
 
.logo {
    display: flex;
    align-items: center;
    gap: 8px;
    flex-shrink: 0;
}
 
.logo-mark { width: 24px; height: 24px; flex-shrink: 0; }
.logo-mark svg { width: 100%; height: 100%; }
 
.logo-wordmark {
    font-family: var(--mono);
    font-size: 15px;
    letter-spacing: 0.12em;
    color: var(--accent);
    text-transform: uppercase;
    user-select: none;
}
 
.logo-tag {
    font-size: 9px;
    font-weight: 300;
    letter-spacing: 0.18em;
    color: var(--text-dim);
    text-transform: uppercase;
    align-self: flex-end;
    padding-bottom: 2px;
}
 
.header-sep {
    width: 1px;
    height: 20px;
    background: var(--border);
    margin: 0 4px;
    flex-shrink: 0;
}
 
.example-select-wrap {
    display: flex;
    align-items: center;
    gap: 6px;
    min-width: 0;
}
 
.example-select-wrap label {
    font-size: 10px;
    letter-spacing: 0.1em;
    text-transform: uppercase;
    color: var(--text-dim);
    white-space: nowrap;
    flex-shrink: 0;
}
 
select#example-select {
    background: var(--bg);
    border: 1px solid var(--border-lit);
    color: var(--text);
    font-family: var(--sans);
    font-size: 12px;
    padding: 3px 22px 3px 7px;
    border-radius: var(--radius);
    cursor: pointer;
    outline: none;
    appearance: none;
    -webkit-appearance: none;
    background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='10' height='6' viewBox='0 0 10 6'%3E%3Cpath d='M0 0l5 6 5-6z' fill='%235a6070'/%3E%3C/svg%3E");
    background-repeat: no-repeat;
    background-position: right 6px center;
    min-width: 0;
    max-width: 130px;
}
 
select#example-select:hover { border-color: var(--accent); }
 
.header-spacer { flex: 1; min-width: 4px; }
 
#share-btn {
    display: flex;
    align-items: center;
    gap: 5px;
    padding: 6px 12px;
    background: transparent;
    color: var(--text-dim);
    font-family: var(--sans);
    font-size: 12px;
    font-weight: 600;
    letter-spacing: 0.07em;
    text-transform: uppercase;
    border: 1px solid var(--border-lit);
    border-radius: var(--radius);
    cursor: pointer;
    transition: color 0.15s, border-color 0.15s;
    white-space: nowrap;
    flex-shrink: 0;
    -webkit-tap-highlight-color: transparent;
}
 
#share-btn:hover { color: var(--accent); border-color: var(--accent); }
#share-btn:disabled { opacity: 0.4; cursor: not-allowed; }
#share-btn.copied { color: var(--accent);  border-color: var(--accent);  }

#bug-btn {
    display: flex;
    align-items: center;
    gap: 5px;
    padding: 6px 12px;
    background: transparent;
    color: #c94040;
    font-family: var(--sans);
    font-size: 12px;
    font-weight: 600;
    letter-spacing: 0.07em;
    text-transform: uppercase;
    border: 1px solid rgba(224,82,82,0.35);
    border-radius: var(--radius);
    cursor: pointer;
    transition: color 0.15s, border-color 0.15s, background 0.15s;
    white-space: nowrap;
    flex-shrink: 0;
    -webkit-tap-highlight-color: transparent;
}

#bug-btn:hover {
    color: var(--danger);
    border-color: var(--danger);
    background: rgba(224,82,82,0.08);
}
#bug-btn:disabled { opacity: 0.4; cursor: not-allowed; }

/* ── Compiler flag toggles ───────────────────────────────────────────────────── */
.flag-group {
    display: flex;
    align-items: center;
    gap: 5px;
    flex-shrink: 0;
}

.flag-group-label {
    font-size: 10px;
    letter-spacing: 0.1em;
    text-transform: uppercase;
    color: var(--text-dim);
    white-space: nowrap;
    margin-right: 2px;
}

.flag-opt {
    display: flex;
    align-items: center;
    gap: 3px;
    cursor: pointer;
    user-select: none;
    -webkit-tap-highlight-color: transparent;
}

.flag-opt input[type="checkbox"] {
    appearance: none;
    -webkit-appearance: none;
    width: 11px;
    height: 11px;
    border: 1px solid var(--border-lit);
    border-radius: 2px;
    background: var(--bg);
    cursor: pointer;
    flex-shrink: 0;
    transition: background 0.15s, border-color 0.15s;
    position: relative;
}

.flag-opt input[type="checkbox"]:checked {
    background: var(--accent);
    border-color: var(--accent);
}

.flag-opt input[type="checkbox"]:checked::after {
    content: '';
    position: absolute;
    left: 2px;
    top: 0px;
    width: 4px;
    height: 7px;
    border: 1.5px solid #050608;
    border-top: none;
    border-left: none;
    transform: rotate(45deg);
}

.flag-opt span {
    font-size: 10px;
    letter-spacing: 0.08em;
    color: var(--text-dim);
    white-space: nowrap;
    transition: color 0.15s;
}

.flag-opt input[type="checkbox"]:checked + span {
    color: var(--accent);
}
 
#run-btn {
    display: flex;
    align-items: center;
    gap: 6px;
    padding: 7px 16px;
    background: var(--accent);
    color: #050608;
    font-family: var(--sans);
    font-size: 12px;
    font-weight: 700;
    letter-spacing: 0.08em;
    text-transform: uppercase;
    border: none;
    border-radius: var(--radius);
    cursor: pointer;
    transition: background 0.15s, transform 0.1s;
    white-space: nowrap;
    flex-shrink: 0;
    -webkit-tap-highlight-color: transparent;
    touch-action: manipulation;
}
 
#run-btn:hover  { background: #f2c76a; }
#run-btn:active { transform: scale(0.96); }
#run-btn:disabled {
    background: var(--border-lit);
    color: var(--text-dim);
    cursor: not-allowed;
    transform: none;
}
 
.btn-icon { font-size: 13px; line-height: 1; }
.btn-label-text {}
 
.spin {
    display: inline-block;
    width: 12px;
    height: 12px;
    border: 2px solid rgba(0,0,0,0.3);
    border-top-color: #0c0d0f;
    border-radius: 50%;
    animation: spin 0.7s linear infinite;
}
 
@keyframes spin { to { transform: rotate(360deg); } }
 
#ad-bar {
    display: flex;
    align-items: center;
    justify-content: center;
    height: var(--ad-bar-h);
    background: var(--bg);
    border-bottom: 1px solid var(--border);
    flex-shrink: 0;
    overflow: hidden;
}
 
#ad-bar ins { display: block; }
 
@media (max-width: 680px) {
    :root { --ad-bar-h: 116px; }
    #ad-bar { padding: 8px 0; }
}
 
main {
    display: grid;
    grid-template-columns: 1fr 1fr;
    min-height: 0;
    overflow: hidden;
    position: relative;
}
 
.pane {
    display: flex;
    flex-direction: column;
    min-height: 0;
    overflow: hidden;
}
 
.pane + .pane { border-left: 1px solid var(--border); }
 
.pane-header {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 0 12px;
    height: 34px;
    flex-shrink: 0;
    border-bottom: 1px solid var(--border);
    background: var(--panel);
}
 
.pane-title {
    font-size: 10px;
    font-weight: 600;
    letter-spacing: 0.18em;
    text-transform: uppercase;
    color: var(--text-dim);
}
 
.pane-badge {
    font-family: var(--mono);
    font-size: 10px;
    padding: 1px 6px;
    border-radius: 2px;
    margin-left: auto;
}
 
.badge-ok    { background: rgba(82,201,126,0.15); color: var(--success); }
.badge-err   { background: rgba(224,82,82,0.15);  color: var(--danger);  }
.badge-run   { background: rgba(0,170,255,0.10);  color: var(--accent);  }
.badge-idle  { background: var(--border);          color: var(--text-dim);}
.badge-share { background: rgba(91,140,255,0.12); color: var(--accent2); }
 
#editor-pane { background: #050608; }
#monaco-container { flex: 1; min-height: 0; }
 
#output-pane { background: var(--bg); }
 
#output-wrap {
    flex: 1;
    overflow-y: auto;
    padding: 14px 16px;
    font-family: var(--mono);
    font-size: 12.5px;
    line-height: 1.7;
    -webkit-overflow-scrolling: touch;
}
 
#output-wrap::-webkit-scrollbar         { width: 5px; }
#output-wrap::-webkit-scrollbar-track   { background: transparent; }
#output-wrap::-webkit-scrollbar-thumb   { background: var(--border-lit); border-radius: 3px; }
 
#output-wrap:empty::after {
    content: 'Run your program to see output here.';
    color: var(--text-mute);
    font-family: var(--sans);
    font-size: 13px;
}
 
.out-line         { white-space: pre-wrap; word-break: break-all; }
.out-compiler     { color: var(--text-dim); }
.out-path         { color: var(--accent2); }
.out-error        { color: var(--danger); }
.out-warn         { color: var(--accent); }
.out-normal       { color: var(--text); }
.out-meta         { color: var(--text-mute); font-family: var(--sans); font-size: 11px; }
.out-section      {
    color: var(--text-dim);
    border-top: 1px solid var(--border);
    margin: 6px 0 4px;
    padding-top: 6px;
    font-family: var(--sans);
    font-size: 10px;
    letter-spacing: 0.15em;
    text-transform: uppercase;
}
 
#err-banner {
    display: none;
    align-items: center;
    gap: 8px;
    padding: 7px 16px;
    background: rgba(224,82,82,0.12);
    border-bottom: 1px solid rgba(224,82,82,0.25);
    font-size: 12px;
    color: var(--danger);
    flex-shrink: 0;
}
#err-banner.show { display: flex; }
 
#share-toast {
    position: fixed;
    bottom: 48px;
    left: 50%;
    transform: translateX(-50%) translateY(12px);
    background: var(--panel);
    border: 1px solid var(--border-lit);
    border-radius: var(--radius);
    padding: 10px 16px;
    font-size: 12px;
    color: var(--text);
    font-family: var(--mono);
    white-space: nowrap;
    opacity: 0;
    pointer-events: none;
    transition: opacity 0.2s, transform 0.2s;
    z-index: 1000;
    max-width: 90vw;
    overflow: hidden;
    text-overflow: ellipsis;
}
 
#share-toast.show {
    opacity: 1;
    transform: translateX(-50%) translateY(0);
    pointer-events: all;
}
 
#share-toast .toast-url {
    color: var(--accent2);
    cursor: pointer;
    text-decoration: underline;
    text-decoration-color: transparent;
    transition: text-decoration-color 0.15s;
}
 
#share-toast .toast-url:hover { text-decoration-color: var(--accent2); }
 
footer {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 0 12px;
    border-top: 1px solid var(--border);
    background: var(--panel);
    font-size: 11px;
    color: var(--text-dim);
    letter-spacing: 0.05em;
}
 
.status-dot {
    width: 6px;
    height: 6px;
    border-radius: 50%;
    background: var(--text-mute);
    flex-shrink: 0;
    transition: background 0.3s;
}
 
.status-dot.ok   { background: var(--success); box-shadow: 0 0 6px var(--success); }
.status-dot.err  { background: var(--danger);  box-shadow: 0 0 6px var(--danger);  }
.status-dot.busy { background: var(--accent);  animation: pulse 1s ease-in-out infinite; }
 
@keyframes pulse { 0%,100% { opacity:1; } 50% { opacity:0.4; } }
 
.status-text { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.status-right { margin-left: auto; flex-shrink: 0; }
 
.kbd {
    display: inline-flex;
    align-items: center;
    font-family: var(--mono);
    font-size: 10px;
    color: var(--text-mute);
    background: var(--border);
    border: 1px solid var(--border-lit);
    border-radius: 2px;
    padding: 1px 4px;
}
 
#mobile-tabs {
    display: none;
    grid-template-columns: 1fr 1fr;
    border-bottom: 1px solid var(--border);
    background: var(--panel);
    flex-shrink: 0;
}
 
.mob-tab {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 6px;
    height: var(--tab-h);
    font-size: 11px;
    font-weight: 600;
    letter-spacing: 0.14em;
    text-transform: uppercase;
    color: var(--text-dim);
    cursor: pointer;
    border-bottom: 2px solid transparent;
    transition: color 0.15s, border-color 0.15s;
    -webkit-tap-highlight-color: transparent;
    user-select: none;
}
 
.mob-tab.active { color: var(--accent); border-bottom-color: var(--accent); }
.mob-tab-icon { font-size: 13px; }
 
#terms-overlay {
    position: fixed;
    inset: 0;
    z-index: 10000;
    background: rgba(8, 9, 11, 0.92);
    backdrop-filter: blur(6px);
    -webkit-backdrop-filter: blur(6px);
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 20px;
    animation: overlay-in 0.25s ease;
}
 
@keyframes overlay-in  { from { opacity:0; } to { opacity:1; } }
#terms-overlay.hiding { animation: overlay-out 0.2s ease forwards; }
@keyframes overlay-out { from { opacity:1; } to { opacity:0; } }
 
.terms-box {
    background: var(--panel);
    border: 1px solid var(--border-lit);
    border-radius: 4px;
    max-width: 560px;
    width: 100%;
    box-shadow: 0 24px 80px rgba(0,0,0,0.7);
    animation: box-in 0.3s cubic-bezier(0.34, 1.4, 0.64, 1);
}
 
@keyframes box-in {
    from { transform: translateY(16px) scale(0.97); opacity: 0; }
    to   { transform: translateY(0)    scale(1);    opacity: 1; }
}
 
.terms-header {
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 18px 20px 14px;
    border-bottom: 1px solid var(--border);
}
 
.terms-header-icon { width: 28px; height: 28px; flex-shrink: 0; }
.terms-title { font-family: var(--mono); font-size: 13px; letter-spacing: 0.12em; color: var(--accent); text-transform: uppercase; }
.terms-subtitle { font-size: 10px; letter-spacing: 0.14em; color: var(--text-dim); text-transform: uppercase; margin-top: 1px; }
 
.terms-body { padding: 18px 20px; display: flex; flex-direction: column; gap: 12px; }
 
.terms-section { display: flex; gap: 12px; align-items: flex-start; }
.terms-section-icon { font-size: 16px; flex-shrink: 0; margin-top: 1px; width: 20px; text-align: center; }
.terms-section-text { font-size: 13px; color: var(--text); line-height: 1.6; }
.terms-section-text strong { color: var(--text); font-weight: 600; }
.terms-section-text .highlight { color: var(--accent); font-weight: 600; }
.terms-divider { height: 1px; background: var(--border); margin: 4px 0; }
 
.terms-footer { padding: 14px 20px 18px; border-top: 1px solid var(--border); display: flex; flex-direction: column; gap: 10px; }
.terms-agree-row { font-size: 11px; color: var(--text-dim); text-align: center; letter-spacing: 0.03em; }
 
.terms-buttons { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
 
.terms-btn {
    display: flex; align-items: center; justify-content: center; gap: 7px;
    padding: 11px 16px; border: none; border-radius: var(--radius);
    font-family: var(--sans); font-size: 13px; font-weight: 700;
    letter-spacing: 0.07em; text-transform: uppercase; cursor: pointer;
    transition: opacity 0.15s, transform 0.1s;
    -webkit-tap-highlight-color: transparent;
}
.terms-btn:active { transform: scale(0.97); }
.terms-btn-accept { background: var(--success); color: #07130d; }
.terms-btn-accept:hover { opacity: 0.88; }
.terms-btn-reject { background: rgba(224,82,82,0.15); color: var(--danger); border: 1px solid rgba(224,82,82,0.3); }
.terms-btn-reject:hover { background: rgba(224,82,82,0.22); }
 
#app.rejected { pointer-events: none; filter: grayscale(1) brightness(0.3); user-select: none; }
 
.rejected-banner {
    display: none; position: fixed; inset: 0; z-index: 10001;
    align-items: center; justify-content: center; flex-direction: column; gap: 14px;
    background: rgba(8,9,11,0.95); color: var(--text-dim); font-size: 14px;
    text-align: center; padding: 24px; pointer-events: all;
}
.rejected-banner.show { display: flex; }
.rejected-banner-title { font-family: var(--mono); font-size: 15px; color: var(--danger); letter-spacing: 0.1em; text-transform: uppercase; }
.rejected-banner-sub { font-size: 12px; color: var(--text-mute); max-width: 320px; line-height: 1.6; }

#bug-overlay {
    position: fixed;
    inset: 0;
    z-index: 10000;
    background: rgba(8, 9, 11, 0.92);
    backdrop-filter: blur(6px);
    -webkit-backdrop-filter: blur(6px);
    display: none;
    align-items: center;
    justify-content: center;
    padding: 20px;
}

#bug-overlay.show {
    display: flex;
    animation: overlay-in 0.2s ease;
}

#bug-overlay.hiding { animation: overlay-out 0.18s ease forwards; }

.bug-box {
    background: var(--panel);
    border: 1px solid rgba(224,82,82,0.3);
    border-radius: 4px;
    max-width: 520px;
    width: 100%;
    box-shadow: 0 24px 80px rgba(0,0,0,0.75), 0 0 0 1px rgba(224,82,82,0.08);
    animation: box-in 0.28s cubic-bezier(0.34, 1.4, 0.64, 1);
}

.bug-header {
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 16px 20px 13px;
    border-bottom: 1px solid var(--border);
}

.bug-header-icon {
    width: 26px; height: 26px; flex-shrink: 0;
    display: flex; align-items: center; justify-content: center;
    font-size: 18px; line-height: 1;
}

.bug-title { font-family: var(--mono); font-size: 12px; letter-spacing: 0.12em; color: var(--danger); text-transform: uppercase; }
.bug-subtitle { font-size: 10px; letter-spacing: 0.12em; color: var(--text-dim); text-transform: uppercase; margin-top: 1px; }

.bug-body { padding: 18px 20px 16px; display: flex; flex-direction: column; gap: 12px; }
.bug-body .terms-section-text { font-size: 13px; color: var(--text); line-height: 1.65; }
.bug-body .terms-section-text strong { color: var(--text); font-weight: 600; }

.bug-note {
    font-size: 11px; color: var(--text-mute); font-family: var(--mono);
    background: var(--bg); border: 1px solid var(--border); border-radius: var(--radius);
    padding: 8px 12px; line-height: 1.6;
}

.bug-footer { padding: 12px 20px 16px; border-top: 1px solid var(--border); display: flex; flex-direction: column; gap: 8px; }
.bug-confirm-row { font-size: 11px; color: var(--text-mute); text-align: center; letter-spacing: 0.03em; }
.bug-buttons { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }

.bug-btn-cancel {
    display: flex; align-items: center; justify-content: center; gap: 7px;
    padding: 10px 16px; border-radius: var(--radius);
    font-family: var(--sans); font-size: 13px; font-weight: 700;
    letter-spacing: 0.07em; text-transform: uppercase; cursor: pointer;
    transition: opacity 0.15s, transform 0.1s, background 0.15s;
    -webkit-tap-highlight-color: transparent;
    background: rgba(255,255,255,0.04); color: var(--text-dim); border: 1px solid var(--border-lit);
}
.bug-btn-cancel:hover { background: rgba(255,255,255,0.07); color: var(--text); }
.bug-btn-cancel:active { transform: scale(0.97); }

.bug-btn-report {
    display: flex; align-items: center; justify-content: center; gap: 7px;
    padding: 10px 16px; border-radius: var(--radius);
    font-family: var(--sans); font-size: 13px; font-weight: 700;
    letter-spacing: 0.07em; text-transform: uppercase; cursor: pointer;
    transition: opacity 0.15s, transform 0.1s, background 0.15s;
    -webkit-tap-highlight-color: transparent;
    background: rgba(224,82,82,0.18); color: var(--danger); border: 1px solid rgba(224,82,82,0.4);
}
.bug-btn-report:hover { background: rgba(224,82,82,0.28); border-color: var(--danger); }
.bug-btn-report:active { transform: scale(0.97); }
.bug-btn-report:disabled { opacity: 0.4; cursor: not-allowed; transform: none; }
 
@media (max-width: 680px) {
    :root { --header-h: 50px; --ad-bar-h: 116px; }
    .header-sep, .logo-tag, .status-right { display: none; }
    .example-select-wrap label { display: none; }
    select#example-select { max-width: 90px; font-size: 11px; }
    .logo-wordmark { font-size: 14px; }
    #run-btn { padding: 9px 18px; font-size: 13px; }
    #share-btn { padding: 6px 10px; }
    #share-btn .share-label { display: none; }
    #bug-btn .bug-label { display: none; }
    #bug-btn { padding: 6px 10px; }
    .flag-group-label { display: none; }
    .flag-opt span { display: none; }
    #mobile-tabs { display: grid; }
    main { display: flex; flex-direction: column; }
    #mobile-tabs { order: -1; }
    .pane { flex: 1; min-height: 0; }
    .pane-header { display: none; }
    #output-wrap { padding: 12px 14px; font-size: 13px; }
    footer { padding: 0 10px; font-size: 10px; }
    .status-dot { width: 5px; height: 5px; }
    .terms-buttons { grid-template-columns: 1fr; }
    .terms-btn { padding: 13px 16px; }
    .terms-body { gap: 10px; }
    .bug-buttons { grid-template-columns: 1fr; }
    .bug-btn-cancel, .bug-btn-report { padding: 13px 16px; }
}
 
@media (max-width: 380px) {
    #run-btn .btn-label-text { display: none; }
    #run-btn { padding: 9px 14px; }
    .logo-wordmark { font-size: 13px; }
}
</style>
</head>
 
<body>
 
<div id="terms-overlay">
  <div class="terms-box">
    <div class="terms-header">
      <div class="terms-header-icon">
        <svg viewBox="0 0 28 28" fill="none" xmlns="http://www.w3.org/2000/svg">
          <polygon points="14,2 26,24 2,24" fill="none" stroke="#00aaff" stroke-width="1.5"/>
          <polygon points="14,8 21,21 7,21" fill="none" stroke="#00aaff" stroke-width="0.8" opacity="0.5"/>
          <circle cx="14" cy="14" r="1.5" fill="#00aaff"/>
        </svg>
      </div>
      <div>
        <div class="terms-title">IDEKA Online Compiler</div>
        <div class="terms-subtitle">Terms of Use &amp; Usage Policy</div>
      </div>
    </div>
    <div class="terms-body">
      <div class="terms-section">
        <div class="terms-section-icon">⚡</div>
        <div class="terms-section-text">Code you submit is <strong>compiled and executed</strong> in an isolated sandbox. Each run is independent and nothing is stored after execution completes.</div>
      </div>
      <div class="terms-divider"></div>
      <div class="terms-section">
        <div class="terms-section-icon">🔑</div>
        <div class="terms-section-text"><span class="highlight">Never submit sensitive information</span> - including API keys, passwords, tokens, private keys, or any personal data. Treat all submitted code as public.</div>
      </div>
      <div class="terms-section">
        <div class="terms-section-icon">🚫</div>
        <div class="terms-section-text">Do not attempt to use this service to circumvent sandbox restrictions, attack infrastructure, or generate malicious code. Abuse will result in permanent IP bans.</div>
      </div>
      <div class="terms-section">
        <div class="terms-section-icon">⏱</div>
        <div class="terms-section-text">The free tier is limited to <strong>5 requests per minute</strong>. Programs are killed after 5 seconds of runtime. Higher limits are available via paid API keys.</div>
      </div>
      <div class="terms-section">
        <div class="terms-section-icon">📋</div>
        <div class="terms-section-text">This service is provided as-is with no uptime guarantees. By continuing you agree to use it responsibly and accept these terms.</div>
      </div>
    </div>
    <div class="terms-footer">
      <div class="terms-agree-row">You must accept to use the compiler</div>
      <div class="terms-buttons">
        <button class="terms-btn terms-btn-reject" id="terms-reject">✕ &nbsp;Decline</button>
        <button class="terms-btn terms-btn-accept" id="terms-accept">✓ &nbsp;Accept</button>
      </div>
    </div>
  </div>
</div>

<div id="bug-overlay">
  <div class="bug-box">
    <div class="bug-header">
      <div class="bug-header-icon">🐛</div>
      <div>
        <div class="bug-title">Report a Bug</div>
        <div class="bug-subtitle">Compiler &amp; Output Feedback</div>
      </div>
    </div>
    <div class="bug-body">
      <div class="terms-section">
        <div class="terms-section-icon">📤</div>
        <div class="terms-section-text">Do you want to report <strong>your current program and compiler output</strong> to the developers?</div>
      </div>
      <div class="terms-section">
        <div class="terms-section-icon">ℹ️</div>
        <div class="terms-section-text">This will send your <strong>source code</strong> and the <strong>last compiler output</strong> to the IDEKA development team to help diagnose issues.</div>
      </div>
      <div class="bug-note">Reports are sent anonymously. Do not include passwords, API keys, or other sensitive data in your code before submitting.</div>
    </div>
    <div class="bug-footer">
      <div class="bug-confirm-row">Your code and output will be sent to the developers</div>
      <div class="bug-buttons">
        <button class="bug-btn-cancel" id="bug-cancel">✕ &nbsp;No, Cancel</button>
        <button class="bug-btn-report" id="bug-confirm">🐛 &nbsp;Yes, Report</button>
      </div>
    </div>
  </div>
</div>
 
<div class="rejected-banner" id="rejected-banner">
  <div class="rejected-banner-title">Access Declined</div>
  <div class="rejected-banner-sub">You declined the terms of use. Close this tab or navigate away to leave.</div>
</div>
 
<div id="share-toast"></div>
 
<div id="app">
 
  <header>
    <div class="logo">
      <div class="logo-mark">
        <svg viewBox="0 0 28 28" fill="none" xmlns="http://www.w3.org/2000/svg">
          <polygon points="14,2 26,24 2,24" fill="none" stroke="#00aaff" stroke-width="1.5"/>
          <polygon points="14,8 21,21 7,21" fill="none" stroke="#00aaff" stroke-width="0.8" opacity="0.5"/>
          <circle cx="14" cy="14" r="1.5" fill="#00aaff"/>
        </svg>
      </div>
      <span class="logo-wordmark">IDEKA</span>
      <span class="logo-tag">online compiler</span>
    </div>
 
    <div class="header-sep"></div>
 
    <div class="example-select-wrap">
      <label for="example-select">Examples</label>
      <select id="example-select">
        <option value="">- load -</option>
        <optgroup label="Programs">
        <option value="hello">Hello World</option>
        <option value="fibonacci">Fibonacci</option>
        <option value="fizzbuzz">FizzBuzz</option>
        <option value="structs">Structs</option>
        <option value="objects">Objects &amp; Defer</option>
        <option value="strings">Strings</option>
        <option value="type_funcs">Type Function</option>
        <option value="metaprogramming1">Metaprogramming 1</option>
        <option value="metaprogramming2">Metaprogramming 2</option>
        </optgroup>
        <optgroup label="Keywords">
@@EXAMPLE_OPTIONS@@
        </optgroup>
      </select>
    </div>
 
    <div class="header-spacer"></div>

    <button id="bug-btn" title="Report a bug with the current code and output">
      <span class="btn-icon">🐛</span>
      <span class="bug-label btn-label-text">Bug</span>
    </button>
 
    <button id="share-btn" title="Share this code">
      <span class="btn-icon">⎘</span>
      <span class="share-label btn-label-text">Share</span>
    </button>

    <div class="flag-group">
      <span class="flag-group-label">Borrow</span>
      <label class="flag-opt" title="Enable borrow checker (errors)">
        <input type="checkbox" id="flag-borrowcheck">
        <span>check</span>
      </label>
      <label class="flag-opt" title="Enable borrow checker (warnings only)">
        <input type="checkbox" id="flag-borrowcheck-warn">
        <span>warn</span>
      </label>
    </div>

    <div class="flag-group">
      <span class="flag-group-label">Effects</span>
      <label class="flag-opt" title="Enable effect checker (errors)">
        <input type="checkbox" id="flag-effects">
        <span>check</span>
      </label>
      <label class="flag-opt" title="Enable effect checker (warnings only)">
        <input type="checkbox" id="flag-effects-warn">
        <span>warn</span>
      </label>
    </div>
 
    <button id="run-btn" title="Run (Ctrl+Enter)">
      <span class="btn-icon">▶</span>
      <span class="btn-label-text btn-label">Run</span>
    </button>
  </header>
 
  <div id="ad-bar">
    <ins class="adsbygoogle"
         style="display:inline-block;width:728px;height:90px"
         data-ad-client="ca-pub-XXXXXXXXXXXXXXXX"
         data-ad-slot="XXXXXXXXXX"></ins>
  </div>
 
  <main>
    <div id="mobile-tabs">
      <div class="mob-tab active" data-tab="editor"><span class="mob-tab-icon">✎</span> Editor</div>
      <div class="mob-tab" data-tab="output" id="output-tab"><span class="mob-tab-icon">▤</span> Output</div>
    </div>
 
    <div class="pane" id="editor-pane">
      <div class="pane-header">
        <span class="pane-title">Editor</span>
        <span class="pane-badge badge-idle" id="editor-badge">main.idk</span>
      </div>
      <div id="monaco-container"></div>
    </div>
 
    <div class="pane" id="output-pane">
      <div class="pane-header">
        <span class="pane-title">Output</span>
        <span class="pane-badge badge-idle" id="output-badge">idle</span>
      </div>
      <div id="err-banner" role="alert"></div>
      <div id="output-wrap" role="log" aria-live="polite"></div>
    </div>
  </main>
 
  <footer>
    <div class="status-dot" id="status-dot"></div>
    <span class="status-text" id="status-text">Ready</span>
    <span class="status-right">
      <span class="kbd">Ctrl</span>&nbsp;<span class="kbd">↵</span>
    </span>
  </footer>
 
</div>
 
<script src="https://cdnjs.cloudflare.com/ajax/libs/monaco-editor/0.46.0/min/vs/loader.min.js"></script>
<script>
"use strict";
 
const SHARED_CODE_B64  = <?= $js_shared_code ?>;
const SHARE_ERROR      = <?= $js_share_error ?>;
const CURRENT_SHARE_ID = <?= $js_current_share ?>;
let   activeShareId    = CURRENT_SHARE_ID;

const BUG_WEBHOOK = "@@BUG_WEBHOOK@@";
 
const EXAMPLES = {
@@EXAMPLES@@
    hello: `#import <standard.idk>;
 
using standard::io::console;
 
def main() -> int
{
    println("Hello, World!");
    return 0;
};`,
    fibonacci: `#import <standard.idk>;
 
using standard::io::console;
 
def fib(int n) -> int
{
    if (n <= 1) { return n; };
    return fib(n - 1) + fib(n - 2);
};
 
def main() -> int
{
    for (int i = 0; i <= 10; i++)
    {
        println(f"fib({i}) = {fib(i)}");
    };
    return 0;
};`,
    fizzbuzz: `#import <standard.idk>;
 
using standard::io::console;
 
def main() -> int
{
    for (int i = 1; i <= 30; i++)
    {
        if (i % 15 == 0)       { println("FizzBuzz"); }
        elif (i % 3 == 0)      { println("Fizz"); }
        elif (i % 5 == 0)      { println("Buzz"); }
        else                   { println(f"{i}"); };
    };
    return 0;
};`,
    structs: `#import <standard.idk>;
 
using standard::io::console;
 
struct Vec3
{
    float x, y, z;
};
 
dot(Vec3 a, Vec3 b) -> float -> a.x * b.x + a.y * b.y + a.z * b.z;
 
main() -> int
{
    Vec3 u = { x = 1.0f, y = 2.0f, z = 3.0f };
    Vec3 v = { x = 4.0f, y = 5.0f, z = 6.0f };
    float d = dot(u, v);
    println(f"dot(u, v) = {d}");
    return 0;
};`,
    objects: `#import <standard.idk>;
 
using standard::io::console;
 
object Counter
{
    int value;
    def __init(int start) -> this { this.value = start; return this; };
    def __exit() -> void { return; };
    def __expr() -> Counter* { return this; };
    def increment() -> void { this.value++; return; };
    def decrement() -> void { this.value--; return; };
    def get() -> int { return this.value; };
};
 
def main() -> int
{
    Counter c = 0;
    defer c.__exit();
    c.increment();
    #";
    #";
    println(f"Counter = {c.get()}");
    c.decrement();
    println(f"Counter = {c.get()}");
    return 0;
};`,
    strings: `#import <standard.idk>;
 
using standard::io::console;
 
def main() -> int
{
    string name = "IDEKA\\0";
    int    ver  = 2;
    println(f"Language: {name}");
    println(f"Version:  {ver}");
    println(f"Hello from {name} v{ver}!");
    return 0;
};`,
    type_funcs: `#import <standard.idk>;
 
using standard::io::console;

"".f() -> ""
{
    return f"{_}, World!";
};

def main() -> int
{
    byte* x = "Hello";
    println(x.f());
    return 0;
};`,
    metaprogramming1: `#import <standard.idk>;

using standard::io::console;

comptime
{
    compiler.io.console.println("Stage 1: deciding types");

    byte*[] types = ["int", "float"],
            tags  = ["INT", "FLOAT"];
    int     count = 2;
    byte*   T, TAG;

    for (int idx = 0; idx < count; idx++)
    {
        T   = types[idx];
        TAG = tags[idx];

        emitideka
        {
            comptime
            {
                compiler.io.console.println(f"Stage 2: generating for type {$~$T}, tag {$~$TAG}");
                emitideka
                {
                    def ~$f"clamp_{T}"(~$T val, ~$T lo, ~$T hi) -> ~$T
                    {
                        if (val < lo) { return lo; };
                        if (val > hi) { return hi; };
                        return val;
                    };

                    def ~$f"is_{T}"(~$T x) -> bool
                    {
                        return true;
                    };
                };
            };
        };
    };

    emitideka
    {
        def main() -> int
        {
            println(f"{clamp_int(15, 0, 10)}");
            println(f"{clamp_float(0.3f, 0.5f, 1.0f)}");
            return 0;
        };
    };
};`,
    metaprogramming2: `///
    metademo.idk -- a CLI calculator whose dispatch is built entirely
    at compile time via comptime + emitideka.
///

#import <standard.idk>;

using standard::io::console;

macro clamp(v, lo, hi)
{
    (v if (v > lo) else lo) if ((v if (v > lo) else lo) < hi) else hi
};

macro ct_fact(n)
{
    n * ct_fact(n - 1) if (n > 1) else 1
};

macro named_print(val)
{
    println(f"{$val} = {val}")
};

#def NUM_OPS 4;

comptime
{
    byte*[NUM_OPS] op_names = ["add", "sub", "mul", "div"],
                   op_syms  = ["+",   "-",   "*",   "/"],
                   op_exprs = ["a + b", "a - b", "a * b", "a / b"];

    compiler.io.console.println("[comptime] generating op handlers...");

    int i;
    byte* nm, expr;
    while (i < NUM_OPS)
    {
        nm   = op_names[i];
        expr = op_exprs[i];
        compiler.io.console.println(f"[comptime]   op_{nm}");
        emitideka
        {
            def ~$i"op_{}":{nm} (int a, int b) -> int { return ~$expr; };
        };
        i++;
    };

    compiler.io.console.println("[comptime] generating dispatch...");
    emitideka { def dispatch(int id, int a, int b) -> int;  };
    emitideka
    {
        def dispatch(int id, int a, int b) -> int
        {
            switch (id)
            {
    }#;

    int j, jv;
    while (j < NUM_OPS)
    {
        nm = op_names[j];
        jv = j;
        emitideka
        {
                case (~$f"{jv}") { return ~$i"op_{}":{nm;} (a, b); }
        };
        j++;
    };

    emitideka
    {
                default { return -1; };
           #};
       #};
    };

    emitideka
    {
        byte*[NUM_OPS] g_op_names = [g"add", g"sub", g"mul", g"div"],
                       g_op_syms  = [g"+",   g"-",   g"*",   g"/"];
    };

    int fingerprint = ct_fact(6);
    compiler.io.console.println(f"[comptime] fingerprint = {fingerprint}");
    emitideka { int g_fingerprint = ~$f"{fingerprint}"; };
    compiler.io.console.println("[comptime] done.");
};

def usage(byte* prog) -> void
{
    println(f"usage: {prog} <op> <a> <b>");
    println(g"ops:");
    int i = 0;
    while (i < NUM_OPS)
    {
        println(f"  {g_op_names[i]}  ({g_op_syms[i]})");
        i++;
    };
    println(f"build fingerprint: {g_fingerprint}");
};

def find_op(byte* name, int len) -> int
{
    int i, j, match;
    byte* candidate;
    while (i < NUM_OPS)
    {
        candidate = g_op_names[i];
        j = 0; match = 1;
        while (j < len)
        {
            { match = 0; break; } if (name[j] != candidate[j]);
            j++;
        };
        { return i; } if (match == 1);
        i++;
    };
    return -1;
};

def main() -> int
{
    int demo = clamp(42, 0, 100);
    named_print(demo);
    byte* prog = g"metademo";
    byte* op_name = g"div";
    int op_len = 3, a = 21, b = 3;
    int op_id = find_op(op_name, op_len);
    if (op_id < 0) { println(g"unknown op"); usage(prog); return 1; };
    int result = dispatch(op_id, a, b);
    println(f"{a} {g_op_syms[op_id]} {b} = {result}");
    println(f"stored in '{$result}': {result}");
    return 0;
};`
};
 
const DEFAULT_CODE = SHARED_CODE_B64
    ? atob(SHARED_CODE_B64)
    : EXAMPLES.hello;
 
const runBtn      = document.getElementById("run-btn");
const shareBtn    = document.getElementById("share-btn");
const bugBtn      = document.getElementById("bug-btn");
const outputWrap  = document.getElementById("output-wrap");
const statusDot   = document.getElementById("status-dot");
const statusText  = document.getElementById("status-text");
const outputBadge = document.getElementById("output-badge");
const editorBadge = document.getElementById("editor-badge");
const errBanner   = document.getElementById("err-banner");
const exampleSel  = document.getElementById("example-select");
const editorPane  = document.getElementById("editor-pane");
const outputPane  = document.getElementById("output-pane");
const outputTab   = document.getElementById("output-tab");
const mobileTabs  = document.getElementById("mobile-tabs");
const shareToast  = document.getElementById("share-toast");
const bugOverlay  = document.getElementById("bug-overlay");
const bugCancel   = document.getElementById("bug-cancel");
const bugConfirm  = document.getElementById("bug-confirm");
 
const isMobile = () => window.innerWidth <= 680;
 
function showPane(which) {
    if (!isMobile()) {
        editorPane.style.display = "";
        outputPane.style.display = "";
        return;
    }
    mobileTabs.querySelectorAll(".mob-tab").forEach(t =>
        t.classList.toggle("active", t.dataset.tab === which));
    editorPane.style.display = which === "editor" ? "flex" : "none";
    outputPane.style.display = which === "output" ? "flex" : "none";
    if (which === "editor" && editor) setTimeout(() => editor.layout(), 50);
}
 
(function initPanes() {
    if (isMobile()) outputPane.style.display = "none";
})();
 
mobileTabs.addEventListener("click", e => {
    const tab = e.target.closest(".mob-tab");
    if (tab) showPane(tab.dataset.tab);
});
 
window.addEventListener("resize", () => {
    if (!isMobile()) {
        editorPane.style.display = "";
        outputPane.style.display = "";
        mobileTabs.querySelectorAll(".mob-tab").forEach((t, i) =>
            t.classList.toggle("active", i === 0));
        if (editor) editor.layout();
    }
});
 
if (SHARE_ERROR) {
    errBanner.textContent = "⚠ " + SHARE_ERROR;
    errBanner.classList.add("show");
}
 
if (CURRENT_SHARE_ID) {
    editorBadge.textContent = "shared";
    editorBadge.className = "pane-badge badge-share";
}
 
let editor  = null;
let running = false;
 
require.config({ paths: { vs: "https://cdnjs.cloudflare.com/ajax/libs/monaco-editor/0.46.0/min/vs" } });
 
require(["vs/editor/editor.main"], () => {
 
    monaco.languages.register({ id: "IDEKA" });
 
    monaco.languages.setMonarchTokensProvider("IDEKA", {
        keywords: [
            "alignof","and","as","asm","assert","auto","break","bool","byte","case",
            "catch","cdecl","compiler","comptime","const","constraint","continue","contract","data","def","defer","default",
            "deprecate","do","double","elif","else","emitideka","enum","escape","export","extern","false","fastcall","from",
            "float","for","global","goto","has","heap","if","in","inline","is","int","interface","jump","label",
            "local","long","macro","namespace","noinit","noreturn","not","object","operator","or",
            "private","public","register","return","signed","singinit","sizeof","alignof","typeof","endianof",
            "stack","stdcall","struct","switch","this","thiscall","throw","trait","true",
            "try","uint","ulong","union","unsigned","using","vectorcall","void",
            "volatile","while","xor"
        ],
        tokenizer: {
            root: [
                [/\/\/\//, { token: "comment", next: "@blockComment" }],
                [/\/\/.*$/, "comment"],
                [/#import\b/, "keyword"],
                [/#package\b/, "keyword"],
                [/#warn\b/, "keyword"],
                [/#stop\b/, "keyword"],
                [/#[a-z]+\b/, "keyword.control"],
                [/#(?![a-zA-Z_])/, "operator.hash"],
                [/\bcomptime\b/, "keyword.meta"],
                [/\bcompiler\b/, "keyword.meta"],
                [/\bemitideka\b/, "keyword.meta"],
                [/\bidekavm\b/,   "keyword.meta"],
                [/~\$/, "operator.meta"],
                [/\$(?![a-zA-Z_])/, "operator.meta"],
                [/i"(?:[^"\\]|\\.)*"/, "string.interpolated"],
                [/f"(?:[^"\\]|\\.)*"/, "string.interpolated"],
                [/g"(?:[^"\\]|\\.)*"/, "string.global"],
                [/"(?:[^"\\]|\\.)*"/, "string"],
                [/0x[0-9A-F]+/, "number.hex"],
                [/\b\d+\.\d+f?\b/, "number.float"],
                [/\b\d+(f|d|u|l|ul|b|c)?\b/, "number"],
                [/`\^\^!&=/, "operator"],
                [/`\^\^!\|=/, "operator"],
                [/`\^\^!=/, "operator"],
                [/`\^\^!&/, "operator"],
                [/`\^\^!\|/, "operator"],
                [/`\^\^!/, "operator"],
                [/`\^\^=/, "operator"],
                [/`\^\^/, "operator"],
                [/`!&=/, "operator"],
                [/`!\|=/, "operator"],
                [/`!&/, "operator"],
                [/`!\|/, "operator"],
                [/`&=/, "operator"],
                [/`\|=/, "operator"],
                [/`&/, "operator"],
                [/`\|/, "operator"],
                [/`!/, "operator"],
                [/<<=/, "operator"],
                [/>>=/, "operator"],
                [/<</, "operator"],
                [/>>/, "operator"],
                [/<~/, "operator"],
                [/<-/, "operator"],
                [/->/, "operator"],
                [/!!/, "operator"],
                [/~\$/, "operator"],
                [/\$/, "operator"],
                [/\+\+/, "operator"],
                [/--/, "operator"],
                [/\^\^=/, "operator"],
                [/&=/, "operator"],
                [/\|=/, "operator"],
                [/\^=/, "operator"],
                [/\+=/, "operator"],
                [/-=/, "operator"],
                [/\*=/, "operator"],
                [/\/=/, "operator"],
                [/%=/, "operator"],
                [/\?=/, "operator"],
                [/@=/, "operator"],
                [/==/, "operator"],
                [/!=/, "operator"],
                [/<=/, "operator"],
                [/>=/, "operator"],
                [/</, "operator"],
                [/>/, "operator"],
                [/\^\^/, "operator"],
                [/!&/, "operator"],
                [/!\|/, "operator"],
                [/\?\?/, "operator"],
                [/\?/, "operator"],
                [/\.\./, "operator"],
                [/@/, "operator"],
                [/\^/, "operator"],
                [/[+\-]/, "operator"],
                [/[*\/%]/, "operator"],
                [/[&|]/, "operator"],
                [/!/, "operator"],
                [/=/, "operator"],
                [/~/, "operator"],
                [/::/, "operator"],
                [/:/, "operator"],
                [/\#\"/, "operator"],
                [/[{}]/, "delimiter.curly"],
                [/;/, "delimiter.end"],
                [/[()[\]]/, "delimiter.bracket"],
                [/[,.]/, "delimiter"],
                [/\b[A-Z][a-zA-Z0-9_]*\b/, "type.identifier"],
                [/\b[a-zA-Z_][a-zA-Z0-9_]*\b/, {
                    cases: { "@keywords": "keyword", "@default": "identifier" }
                }],
            ],
            blockComment: [
                [/\/\/\//, { token: "comment", next: "@pop" }],
                [/./, "comment"],
            ],
        }
    });

    monaco.editor.defineTheme("IDEKA-dark", {
        base: "vs-dark",
        inherit: false,
        rules: [
            { token: "comment",             foreground: "3d4450", fontStyle: "italic" },
            { token: "keyword",             foreground: "00aaff", fontStyle: "bold"   },
            { token: "keyword.control",     foreground: "0088dd"                      },
            { token: "keyword.declaration", foreground: "00aaff", fontStyle: "bold"  },
            { token: "keyword.meta",        foreground: "ff2222", fontStyle: "bold"  },
            { token: "string",              foreground: "7ec98f"                      },
            { token: "string.interpolated", foreground: "6dbf82"                      },
            { token: "string.global",       foreground: "5aad70"                      },
            { token: "number",              foreground: "5b8cff"                      },
            { token: "number.float",        foreground: "7baaf7"                      },
            { token: "number.hex",          foreground: "9b7cf7"                      },
            { token: "operator",            foreground: "00aaff"                      },
            { token: "operator.hash",       foreground: "ff2222" },
            { token: "operator.meta",       foreground: "ff2222", fontStyle: "bold"  },
            { token: "delimiter.curly",     foreground: "00aaff"                      },
            { token: "delimiter.end",       foreground: "00aaff"                      },
            { token: "delimiter.bracket",   foreground: "556070"                      },
            { token: "delimiter",           foreground: "4a5060"                      },
            { token: "type.identifier",     foreground: "68c4e8"                      },
            { token: "identifier",          foreground: "c8cdd6"                      },
        ],
        colors: {
            "editor.background":              "#050608",
            "editor.foreground":              "#c8cdd6",
            "editor.lineHighlightBackground": "#0b0e16",
            "editor.selectionBackground":     "#0a2040",
            "editorCursor.foreground":        "#00aaff",
            "editorLineNumber.foreground":    "#00aaff",
            "editorLineNumber.activeForeground": "#66ccff",
            "editorIndentGuide.background":   "#0f1520",
            "editorIndentGuide.activeBackground": "#1a2235",
            "scrollbarSlider.background":     "#1e222940",
            "scrollbarSlider.hoverBackground":"#2e354060",
        }
    });
 
    const mobile = isMobile();
 
    editor = monaco.editor.create(document.getElementById("monaco-container"), {
        value:               DEFAULT_CODE,
        language:            "IDEKA",
        theme:               "IDEKA-dark",
        fontSize:            mobile ? 14 : 13,
        fontFamily:          "'Share Tech Mono', monospace",
        lineHeight:          mobile ? 24 : 22,
        minimap:             { enabled: false },
        scrollBeyondLastLine:false,
        renderLineHighlight: "line",
        padding:             { top: 14, bottom: 14 },
        overviewRulerLanes:  0,
        hideCursorInOverviewRuler: true,
        scrollbar: {
            verticalScrollbarSize:   mobile ? 3 : 6,
            horizontalScrollbarSize: mobile ? 3 : 6,
        },
        automaticLayout: true,
        tabSize:     4,
        insertSpaces:true,
        wordWrap:    "off",
        bracketPairColorization: { enabled: false },
        hover: { enabled: !mobile },
    });
 
    editor.addCommand(
        monaco.KeyMod.CtrlCmd | monaco.KeyCode.Enter,
        () => { if (!running) compile(); }
    );
});
 
exampleSel.addEventListener("change", () => {
    const key = exampleSel.value;
    if (!key || !editor) return;
    editor.setValue(EXAMPLES[key] || "");
    exampleSel.value = "";
    if (!isMobile()) editor.focus();
});
 
function clearOutput() {
    outputWrap.innerHTML = "";
    errBanner.classList.remove("show");
    errBanner.textContent = "";
}
 
function appendLine(text, cls) {
    const line = document.createElement("div");
    line.className = "out-line " + (cls || "out-normal");
    line.textContent = text;
    outputWrap.appendChild(line);
}
 
function appendSection(label) {
    const div = document.createElement("div");
    div.className = "out-section";
    div.textContent = label;
    outputWrap.appendChild(div);
}
 
function setStatus(state, msg) {
    statusDot.className = "status-dot " + (state || "");
    statusText.textContent = msg || "Ready";
}
 
function setBadge(el, cls, text) {
    el.className = "pane-badge " + cls;
    el.textContent = text;
}
 
function colourLine(line) {
    if (/error:/i.test(line))   return "out-error";
    if (/warning:/i.test(line)) return "out-warn";
    if (/^\s*(Executable|Compiled|Bootloader)\s/i.test(line)) return "out-path";
    return "out-normal";
}
 
function shouldHide(line) {
    if (!line.trim()) return false;
    return (
        /^\[DEBUG\]/.test(line) ||
        /^=== IDEKA Compiler Debug Log/.test(line) ||
        /^Debug file location:/.test(line) ||
        /^Working directory:/.test(line) ||
        /^Arguments:/.test(line) ||
        /^={4,}/.test(line) ||
        /^\[COMPILER\]/.test(line) ||
        /^\[PREPROCESSOR\]/.test(line) ||
        /^\[AST\]/.test(line) ||
        /^START DEBUG/.test(line) ||
        /^END DEBUG/.test(line) ||
        /^Target platform:/.test(line) ||
        /^Module triple:/.test(line)
    );
}

let lastOutput = { stdout: "", stderr: "", exitCode: null };

// ── Compiler flag checkboxes (mutex pairs) ────────────────────────────────────
(function() {
    const pairs = [
        ["flag-borrowcheck", "flag-borrowcheck-warn"],
        ["flag-effects",     "flag-effects-warn"],
    ];
    pairs.forEach(([a, b]) => {
        const ca = document.getElementById(a);
        const cb = document.getElementById(b);
        ca.addEventListener("change", () => { if (ca.checked) cb.checked = false; });
        cb.addEventListener("change", () => { if (cb.checked) ca.checked = false; });
    });
})();

function getCompilerFlags() {
    return {
        borrowcheck: document.getElementById("flag-borrowcheck").checked      ? "on"
                   : document.getElementById("flag-borrowcheck-warn").checked ? "warn"
                   : "",
        effects:     document.getElementById("flag-effects").checked           ? "on"
                   : document.getElementById("flag-effects-warn").checked      ? "warn"
                   : "",
    };
}
 
async function compile() {
    if (running || !editor) return;
    running = true;
 
    const code = editor.getValue();
    clearOutput();
 
    runBtn.disabled = true;
    runBtn.querySelector(".btn-label").textContent = "Running…";
    runBtn.querySelector(".btn-icon").innerHTML = '<span class="spin"></span>';
    setStatus("busy", "Compiling…");
    setBadge(outputBadge, "badge-run", "running");
 
    if (isMobile()) showPane("output");
 
    const t0 = performance.now();
 
    try {
        const flags = getCompilerFlags();
        const resp = await fetch("/ide/api/compile", {
            method:  "POST",
            headers: { "Content-Type": "application/json" },
            body:    JSON.stringify({ code, borrowcheck: flags.borrowcheck, effects: flags.effects }),
            signal:  AbortSignal.timeout(45_000),
        });
 
        if (resp.status === 429) {
            showBanner("Rate limit exceeded - max 5 runs per minute.");
            setStatus("err", "Rate limited");
            setBadge(outputBadge, "badge-err", "limited");
            return;
        }
 
        if (!resp.ok) {
            showBanner(`Server error ${resp.status}`);
            setStatus("err", "Server error");
            setBadge(outputBadge, "badge-err", "error");
            return;
        }
 
        const data = await resp.json();
        const elapsed = ((performance.now() - t0) / 1000).toFixed(2);

        lastOutput = {
            stdout:   data.stdout || "",
            stderr:   data.stderr || "",
            exitCode: data.exitCode,
            elapsed,
        };
 
        if (data.stdout && data.stdout.trim()) {
            appendSection("Compiler / Output");
            data.stdout.split("\n").forEach(line => {
                if (!shouldHide(line)) appendLine(line, colourLine(line));
            });
        }
 
        if (data.stderr && data.stderr.trim()) {
            appendSection("Stderr");
            data.stderr.split("\n").forEach(line => appendLine(line, "out-error"));
        }
 
        const exitOk = data.exitCode === 0;
        appendLine(`\nexited ${data.exitCode} · ${elapsed}s`, "out-meta");
 
        if (exitOk) {
            setStatus("ok",  "Finished in " + elapsed + "s");
            setBadge(outputBadge, "badge-ok", "exit 0");
        } else {
            setStatus("err", "Exited " + data.exitCode);
            setBadge(outputBadge, "badge-err", "exit " + data.exitCode);
        }
 
        if (isMobile()) {
            outputTab.querySelector(".mob-tab-icon").textContent = exitOk ? "✓" : "✗";
        }
 
    } catch (err) {
        const msg = err.name === "TimeoutError"
            ? "Request timed out."
            : "Network error: " + err.message;
        showBanner(msg);
        setStatus("err", "Failed");
        setBadge(outputBadge, "badge-err", "error");
    } finally {
        running = false;
        runBtn.disabled = false;
        runBtn.querySelector(".btn-label").textContent = "Run";
        runBtn.querySelector(".btn-icon").textContent = "▶";
    }
}
 
function showBanner(msg) {
    errBanner.textContent = "⚠ " + msg;
    errBanner.classList.add("show");
}
 
runBtn.addEventListener("click", () => { if (!running) compile(); });
 
if (typeof adsbygoogle !== "undefined") { (adsbygoogle = window.adsbygoogle || []).push({}); }
 
let shareToastTimer = null;
 
function showShareToast(msg, isLink) {
    shareToast.innerHTML = isLink
        ? `Link copied - <span class="toast-url" title="${msg}">${msg}</span>`
        : msg;
    shareToast.classList.add("show");
 
    if (isLink) {
        shareToast.querySelector(".toast-url").addEventListener("click", () => {
            navigator.clipboard.writeText(msg).catch(() => {});
        });
    }
 
    clearTimeout(shareToastTimer);
    shareToastTimer = setTimeout(() => shareToast.classList.remove("show"), 4000);
}
 
shareBtn.addEventListener("click", async () => {
    if (!editor) return;
 
    const code = editor.getValue();
    if (!code.trim()) {
        showShareToast("Nothing to share - editor is empty.", false);
        return;
    }
 
    shareBtn.disabled = true;
    shareBtn.querySelector(".btn-icon").innerHTML = '<span class="spin" style="border-top-color:var(--text-dim)"></span>';
 
    try {
        const code_b64 = btoa(unescape(encodeURIComponent(code)));
 
        const resp = await fetch("/ide/?action=share", {
            method:  "POST",
            headers: { "Content-Type": "application/json" },
            body:    JSON.stringify({ code_b64 }),
            signal:  AbortSignal.timeout(10_000),
        });
 
        const data = await resp.json();
 
        if (!resp.ok || data.error) {
            showShareToast("⚠ " + (data.error || "Share failed."), false);
            return;
        }
 
        const url = `${location.origin}/ide/?share=${data.share_id}`;
 
        try {
            await navigator.clipboard.writeText(url);
            shareBtn.classList.add("copied");
            setTimeout(() => shareBtn.classList.remove("copied"), 2000);
        } catch (_) {}
 
        activeShareId = data.share_id;
        history.replaceState(null, '', `?share=${data.share_id}`);
 
        showShareToast(url, true);
 
    } catch (err) {
        showShareToast("⚠ Network error - could not create share link.", false);
    } finally {
        shareBtn.disabled = false;
        shareBtn.querySelector(".btn-icon").textContent = "⎘";
    }
});

function openBugOverlay() {
    bugOverlay.classList.remove("hiding");
    bugOverlay.classList.add("show");
    bugConfirm.disabled = false;
    bugConfirm.textContent = "";
    bugConfirm.innerHTML = "🐛 &nbsp;Yes, Report";
}

function closeBugOverlay() {
    bugOverlay.classList.add("hiding");
    setTimeout(() => bugOverlay.classList.remove("show", "hiding"), 200);
}

bugBtn.addEventListener("click", openBugOverlay);
bugCancel.addEventListener("click", closeBugOverlay);

bugOverlay.addEventListener("click", e => {
    if (e.target === bugOverlay) closeBugOverlay();
});

bugConfirm.addEventListener("click", async () => {
    if (!editor) return;

    bugConfirm.disabled = true;
    bugConfirm.innerHTML = '<span class="spin" style="border-color:rgba(224,82,82,0.3);border-top-color:var(--danger)"></span> &nbsp;Sending…';

    const code    = editor.getValue();
    const stdout  = lastOutput.stdout  || "(no output — run the program first)";
    const stderr  = lastOutput.stderr  || "";
    const exitCode= lastOutput.exitCode !== null ? String(lastOutput.exitCode) : "—";
    const ua      = navigator.userAgent;
    const ts      = new Date().toISOString();

    let shareLink = "(share failed)";
    try {
        const code_b64 = btoa(unescape(encodeURIComponent(code)));
        const shareResp = await fetch("/ide/?action=share", {
            method:  "POST",
            headers: { "Content-Type": "application/json" },
            body:    JSON.stringify({ code_b64 }),
            signal:  AbortSignal.timeout(10_000),
        });
        const shareData = await shareResp.json();
        if (shareResp.ok && shareData.share_id) {
            const id = shareData.share_id;
            activeShareId = id;
            shareLink = "[" + id + "](https://IDEKAspl.org/ide/?share=" + id + ")";
        }
    } catch (_) {}

    const trunc = (s, n) => s.length > n ? s.slice(0, n) + "\n…(truncated)" : s;

    const codeBlock = trunc(code,   900);
    const outBlock  = trunc(stdout, 900);
    const errBlock  = trunc(stderr, 400);

    const payload = {
        username:   "IDEKA Bug Reporter",
        avatar_url: "https://IDEKAspl.org/favicon.ico",
        embeds: [{
            title:       "🐛 Bug Report",
            color:       0xe05252,
            timestamp:   ts,
            fields: [
                { name: "Source Code",      value: "```IDEKA\n" + codeBlock + "\n```", inline: false },
                { name: "Compiler Output",  value: "```\n"     + outBlock  + "\n```", inline: false },
                ...(errBlock.trim() ? [{ name: "Stderr", value: "```\n" + errBlock + "\n```", inline: false }] : []),
                { name: "Exit Code",  value: "`" + exitCode + "`", inline: true },
                { name: "Full Source", value: shareLink,           inline: true },
                { name: "Timestamp",  value: ts,                   inline: true },
                { name: "User Agent", value: ua.slice(0, 200),     inline: false },
            ],
            footer: { text: "IDEKAspl.org online compiler" },
        }]
    };

    try {
        const resp = await fetch(BUG_WEBHOOK, {
            method:  "POST",
            headers: { "Content-Type": "application/json" },
            body:    JSON.stringify(payload),
            signal:  AbortSignal.timeout(10_000),
        });

        if (resp.ok || resp.status === 204) {
            closeBugOverlay();
            showShareToast("✓ Bug report sent — thank you!", false);
        } else {
            bugConfirm.disabled = false;
            bugConfirm.innerHTML = "🐛 &nbsp;Yes, Report";
            showShareToast("⚠ Failed to send report (HTTP " + resp.status + ")", false);
        }
    } catch (err) {
        bugConfirm.disabled = false;
        bugConfirm.innerHTML = "🐛 &nbsp;Yes, Report";
        showShareToast("⚠ Network error — could not send report.", false);
    }
});
 
const TERMS_KEY     = 'IDEKA_terms_accepted_v1';
const termsOverlay  = document.getElementById('terms-overlay');
const rejectedBanner= document.getElementById('rejected-banner');
const appEl         = document.getElementById('app');
 
function dismissTerms() {
    termsOverlay.classList.add('hiding');
    setTimeout(() => { termsOverlay.style.display = 'none'; }, 200);
    localStorage.setItem(TERMS_KEY, '1');
}
 
function rejectTerms() {
    termsOverlay.style.display = 'none';
    window.close();
    setTimeout(() => {
        if (window.history.length > 1) window.history.back();
        setTimeout(() => {
            appEl.classList.add('rejected');
            rejectedBanner.classList.add('show');
        }, 300);
    }, 200);
}
 
if (localStorage.getItem(TERMS_KEY)) {
    termsOverlay.style.display = 'none';
} else {
    document.getElementById('terms-accept').addEventListener('click', dismissTerms);
    document.getElementById('terms-reject').addEventListener('click', rejectTerms);
}
</script>
</body>
</html>