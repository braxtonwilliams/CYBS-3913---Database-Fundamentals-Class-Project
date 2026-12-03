<?php
declare(strict_types=1);

// Needs Workout_Database, with its tables, procedures, functions, and views.
// Defaults match a local XAMPP MariaDB: database Workout_Database, user root, no password.
// Override with WORKOUT_DB_HOST, WORKOUT_DB_PORT, WORKOUT_DB_NAME, WORKOUT_DB_USER, WORKOUT_DB_PASSWORD.
$dbHost = getenv('WORKOUT_DB_HOST') ?: '127.0.0.1';
$dbPort = getenv('WORKOUT_DB_PORT') ?: '3306';
$dbName = getenv('WORKOUT_DB_NAME') ?: 'Workout_Database';
$dbUser = getenv('WORKOUT_DB_USER') ?: 'root';
$dbPass = getenv('WORKOUT_DB_PASSWORD') ?: '';

const EQUIPMENT_TYPES = ['Barbell', 'Dumbbell', 'Cable', 'Machine', 'Bodyweight', 'Kettlebell', 'Band', 'Other'];
const MOVEMENT_TYPES  = ['Bilateral', 'Unilateral'];
const MUSCLE_ROLES    = ['Primary', 'Secondary', 'Stabilizer'];

$pdo = null;
$error = '';
$notice = '';

try {
    $pdo = new PDO(
        "mysql:host={$dbHost};port={$dbPort};dbname={$dbName};charset=utf8mb4",
        $dbUser,
        $dbPass,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC, PDO::ATTR_EMULATE_PREPARES => true]
    );
} catch (PDOException $exception) {
    $error = 'Could not connect to the database. Check the settings at the top of index.php.';
}

if (session_status() !== PHP_SESSION_ACTIVE) {
    session_start();
}
if (empty($_SESSION['csrf'])) {
    $_SESSION['csrf'] = bin2hex(random_bytes(32));
}

$personSpecified = array_key_exists('person', $_POST) || array_key_exists('person', $_GET) || isset($_GET['chart_user']) || isset($_GET['history_user']);
if (array_key_exists('person', $_POST)) $personId = (int)$_POST['person'];
elseif (array_key_exists('person', $_GET)) $personId = (int)$_GET['person'];
elseif (isset($_GET['chart_user'])) $personId = (int)$_GET['chart_user'];
elseif (isset($_GET['history_user'])) $personId = (int)$_GET['history_user'];
else $personId = (int)($_SESSION['person_id'] ?? 0);
if ($personSpecified) $_SESSION['person_id'] = $personId;
if (isset($_POST['selected_session_id']) && $_POST['selected_session_id'] !== '') {
    $selectedSessionId = (int)$_POST['selected_session_id'];
} else {
    $selectedSessionId = (int)($_GET['session_id'] ?? 0);
}
if (isset($_POST['past_session_id']) && $_POST['past_session_id'] !== '') {
    $pastSessionId = (int)$_POST['past_session_id'];
} else {
    $pastSessionId = (int)($_GET['past'] ?? 0);
}
$progressExerciseId = (int)($_POST['exercise'] ?? $_GET['exercise'] ?? $_GET['progress_ex'] ?? 0);
$muscleDaysRaw = (string)($_POST['days'] ?? $_GET['days'] ?? $_GET['muscle_days'] ?? '');
$muscleDays = ctype_digit($muscleDaysRaw) && (int)$muscleDaysRaw > 0 ? (int)$muscleDaysRaw : null;
$historyPage = (int)($_POST['page'] ?? $_GET['page'] ?? 1);
if ($historyPage < 1) $historyPage = 1;

function e(mixed $value): string { return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8'); }

function readmeInline(string $text): string {
    $html = '';
    $offset = 0;
    while (preg_match('/\[([^\]\n]+)\]\((https?:\/\/[^\s)]+)\)/', $text, $match, PREG_OFFSET_CAPTURE, $offset)) {
        $html .= e(substr($text, $offset, $match[0][1] - $offset));
        $html .= '<a href="' . e($match[2][0]) . '">' . e($match[1][0]) . '</a>';
        $offset = $match[0][1] + strlen($match[0][0]);
    }
    return $html . e(substr($text, $offset));
}

function readmeHtml(string $markdown): string {
    $html = '';
    $list = '';
    $paragraph = [];
    $closeParagraph = static function () use (&$html, &$paragraph): void {
        if (!$paragraph) return;
        $html .= '<p>' . readmeInline(implode(' ', $paragraph)) . '</p>';
        $paragraph = [];
    };
    $closeList = static function () use (&$html, &$list): void {
        if ($list === '') return;
        $html .= '</' . $list . '>';
        $list = '';
    };
    foreach (preg_split("/\r\n|\n|\r/", $markdown) ?: [] as $line) {
        $trim = trim($line);
        if ($trim === '') {
            $closeParagraph();
            $closeList();
            continue;
        }
        if (preg_match('/^(#{1,3})\s+(.+)$/', $trim, $match)) {
            $closeParagraph();
            $closeList();
            if (strlen($match[1]) > 1) $html .= '<h3>' . readmeInline($match[2]) . '</h3>';
            continue;
        }
        if (preg_match('/^[-*]\s+(.+)$/', $trim, $match) || preg_match('/^\d+\.\s+(.+)$/', $trim, $match)) {
            $closeParagraph();
            $tag = $trim[0] === '-' || $trim[0] === '*' ? 'ul' : 'ol';
            if ($list !== $tag) {
                $closeList();
                $html .= '<' . $tag . '>';
                $list = $tag;
            }
            $html .= '<li>' . readmeInline($match[1]) . '</li>';
            continue;
        }
        $closeList();
        $paragraph[] = $trim;
    }
    $closeParagraph();
    $closeList();
    return $html;
}
function post(string $key): string { return trim((string)($_POST[$key] ?? '')); }

function friendlyError(Throwable $ex): string {
    if (!$ex instanceof PDOException) return $ex->getMessage();
    $info  = $ex->errorInfo ?? [];
    $state = (string)($info[0] ?? '');
    $code  = (int)($info[1] ?? 0);
    $msg   = (string)($info[2] ?? $ex->getMessage());
    if ($state === '45000') return $msg;
    if ($code === 1062) return 'That is already in use. Try a different email or phone number.';
    if ($code === 4025) return 'One of those values was not accepted. Check the numbers and try again.';
    if ($code === 1452) return 'That refers to something that is not in the log anymore.';
    if ($code === 1305 || $code === 1146) return 'A piece of the database is missing. Check that Workout_Database still has its tables and procedures, then reload.';
    return 'Something went wrong saving that. ' . $msg;
}

function fmtNum(float $v, int $decimals = 2): string {
    $s = number_format($v, $decimals, '.', '');
    return $decimals > 0 ? rtrim(rtrim($s, '0'), '.') : $s;
}
function fmtMinutes(int $m): string {
    if ($m < 1) return 'under a minute';
    if ($m < 60) return $m . ' min';
    $h = intdiv($m, 60);
    $r = $m % 60;
    if ($r === 0) return $h === 1 ? '1 hour' : $h . ' hours';
    return $h . ' hr ' . $r . ' min';
}
function fmtDate(mixed $value, bool $withTime = true): string {
    $ts = strtotime((string)$value);
    if ($ts === false) return (string)$value;
    $day = date('Y-m-d', $ts);
    if ($day === date('Y-m-d')) $when = 'Today';
    elseif ($day === date('Y-m-d', strtotime('-1 day'))) $when = 'Yesterday';
    else $when = date('M j, Y', $ts);
    return $withTime ? $when . ' at ' . date('g:i A', $ts) : $when;
}
function fmtHeight(float $inches): string {
    if ($inches <= 0) return '';
    $total = (int)round($inches);
    return intdiv($total, 12) . "'" . ($total % 12) . '"';
}
function movementLabel(string $movement): string {
    return match ($movement) {
        'Bilateral' => 'both sides',
        'Unilateral' => 'one side',
        default => strtolower($movement),
    };
}
function plural(int $n, string $word): string {
    return $n . ' ' . $word . ($n === 1 ? '' : 's');
}
function isoLocal(mixed $value): string {
    $ts = strtotime((string)$value);
    return $ts === false ? '' : date('Y-m-d\TH:i:s', $ts);
}
function loadForSet(PDO $pdo, int $sessionId, int $exerciseId, float $entered): array {
    $stmt = $pdo->prepare('SELECT equipment_type FROM Exercises WHERE exercise_id=?');
    $stmt->execute([$exerciseId]);
    if ((string)$stmt->fetchColumn() !== 'Bodyweight') return ['weight' => $entered, 'body' => null];
    $stmt = $pdo->prepare('SELECT latest_bodyweight(user_id) FROM Sessions WHERE session_id=?');
    $stmt->execute([$sessionId]);
    $raw = $stmt->fetchColumn();
    $body = ($raw === null || $raw === false || $raw === '') ? 0.0 : (float)$raw;
    return ['weight' => round($body + $entered, 2), 'body' => $body];
}

function pageQuery(array $extra = []): array {
    global $personId, $selectedSessionId, $pastSessionId, $progressExerciseId, $muscleDays, $historyPage;
    $q = [
        'person' => $personId,
        'session_id' => $selectedSessionId,
        'past' => $pastSessionId,
        'exercise' => $progressExerciseId,
        'days' => $muscleDays ?? '',
        'page' => $historyPage > 1 ? $historyPage : '',
    ];
    foreach ($extra as $key => $value) $q[$key] = $value;
    return $q;
}
function buildUrl(array $q): string {
    $hash = (string)($q['hash'] ?? '');
    unset($q['hash']);
    $clean = [];
    foreach ($q as $key => $value) {
        if ($value === null || $value === '' || $value === 0 || $value === '0') continue;
        $clean[$key] = $value;
    }
    $url = 'index.php' . ($clean ? '?' . http_build_query($clean) : '');
    if ($hash !== '') $url .= '#' . $hash;
    return $url;
}
function pageUrl(array $extra = []): string { return buildUrl(pageQuery($extra)); }
function go(array $extra = [], string $notice = '', string $error = '', ?array $old = null): never {
    global $personId;
    $_SESSION['person_id'] = $personId;
    if ($notice !== '') $_SESSION['notice'] = $notice;
    if ($error !== '') $_SESSION['error'] = $error;
    if ($old !== null) $_SESSION['old'] = $old;
    elseif ($error === '') unset($_SESSION['old']);
    header('Location: ' . buildUrl(pageQuery($extra)), true, 303);
    exit;
}
function fields(string $csrf, array $extra = []): string {
    global $personId, $selectedSessionId, $pastSessionId, $progressExerciseId, $muscleDays, $historyPage;
    $data = [
        'csrf' => $csrf,
        'person' => (string)$personId,
        'selected_session_id' => (string)$selectedSessionId,
        'past_session_id' => (string)$pastSessionId,
        'exercise' => (string)$progressExerciseId,
        'days' => (string)($muscleDays ?? ''),
        'page' => $historyPage > 1 ? (string)$historyPage : '',
    ];
    foreach ($extra as $key => $value) $data[$key] = (string)$value;
    $html = '';
    foreach ($data as $key => $value) {
        $html .= '<input type="hidden" name="' . e($key) . '" value="' . e($value) . '">';
    }
    return $html;
}
function groupSets(array $sets): array {
    $groups = [];
    foreach ($sets as $set) $groups[(string)$set['exercise_name']][] = $set;
    return $groups;
}
function renderSets(array $sets, string $csrf, string $returnHash, string $empty): void {
    if (!$sets) { echo '<p class="note">' . e($empty) . '</p>'; return; }
    foreach (groupSets($sets) as $name => $group) {
        echo '<h3>' . e($name) . ' <span class="note">(' . count($group) . ')</span></h3><ol class="sets">';
        foreach ($group as $set) {
            $id = (int)$set['set_id'];
            echo '<li>';
            echo '<form method="post" class="set-line">' . fields($csrf, ['action' => 'update_set', 'set_id' => $id, 'return_hash' => $returnHash]);
            echo '<span class="note">Set ' . e($set['set_number']) . '</span>';
            echo '<input type="number" name="weight" min="0" max="2000" step="0.01" required value="' . e(fmtNum((float)$set['weight'])) . '" aria-label="Weight in pounds" inputmode="decimal">';
            echo '<span>lb ×</span>';
            echo '<input type="number" name="reps" min="1" max="1000" step="1" required value="' . e($set['reps']) . '" aria-label="Reps" inputmode="numeric">';
            echo '<button>Save</button></form>';
            echo '<form method="post" data-confirm="Remove this set?">' . fields($csrf, ['action' => 'delete_set', 'set_id' => $id, 'return_hash' => $returnHash]);
            echo '<button class="text">Remove</button></form>';
            echo '</li>';
        }
        echo '</ol>';
    }
}
function lineChartSvg(array $points, string $yLabel): string {
    $W = 720; $H = 280; $ml = 52; $mr = 16; $mt = 16; $mb = 36;
    $pw = $W - $ml - $mr; $ph = $H - $mt - $mb;
    $vals = array_column($points, 'w');
    $tsAll = array_column($points, 'ts');
    $minV = min($vals); $maxV = max($vals);
    $pad = max(1.0, ($maxV - $minV) * 0.15);
    $yMin = floor($minV - $pad); $yMax = ceil($maxV + $pad);
    if ($yMax <= $yMin) $yMax = $yMin + 1;
    $minT = min($tsAll); $maxT = max($tsAll);
    $x = fn(int $t): float => $maxT === $minT ? $ml + $pw / 2 : $ml + ($t - $minT) / ($maxT - $minT) * $pw;
    $y = fn(float $v): float => $mt + $ph - ($v - $yMin) / ($yMax - $yMin) * $ph;
    $svg = '<svg viewBox="0 0 ' . $W . ' ' . $H . '" width="100%" role="img" aria-label="' . e($yLabel) . ' over time">';
    for ($i = 0; $i <= 4; $i++) {
        $v = $yMin + ($yMax - $yMin) * $i / 4;
        $yy = $y($v);
        $svg .= '<line x1="' . $ml . '" y1="' . round($yy, 1) . '" x2="' . ($W - $mr) . '" y2="' . round($yy, 1) . '" stroke="#e6e6e6"/>';
        $svg .= '<text x="' . ($ml - 6) . '" y="' . round($yy + 4, 1) . '" text-anchor="end" font-size="12" fill="#555">' . e(fmtNum($v, 0)) . '</text>';
    }
    $showYear = ($maxT - $minT) > 300 * 86400;
    $ticks = $maxT === $minT ? 1 : 4;
    for ($i = 0; $i < $ticks; $i++) {
        $t = $maxT === $minT ? $minT : (int)round($minT + ($maxT - $minT) * $i / ($ticks - 1));
        $xx = $x($t);
        $anchor = $ticks > 1 ? ($i === 0 ? 'start' : ($i === $ticks - 1 ? 'end' : 'middle')) : 'middle';
        $svg .= '<text x="' . round($xx, 1) . '" y="' . ($H - 10) . '" text-anchor="' . $anchor . '" font-size="12" fill="#555">' . e(date($showYear ? 'M j, Y' : 'M j', $t)) . '</text>';
    }
    $svg .= '<line x1="' . $ml . '" y1="' . ($mt + $ph) . '" x2="' . ($W - $mr) . '" y2="' . ($mt + $ph) . '" stroke="#999"/>';
    $coords = [];
    foreach ($points as $p) $coords[] = round($x($p['ts']), 1) . ',' . round($y($p['w']), 1);
    if (count($coords) > 1) $svg .= '<polyline points="' . implode(' ', $coords) . '" fill="none" stroke="#222" stroke-width="2" stroke-linejoin="round"/>';
    foreach ($points as $p) {
        $svg .= '<circle cx="' . round($x($p['ts']), 1) . '" cy="' . round($y($p['w']), 1) . '" r="3.5" fill="#222"><title>' . e($p['label'] . ' — ' . fmtNum($p['w']) . ' lb') . '</title></circle>';
    }
    return $svg . '</svg>';
}

$returnWhitelist = ['today', 'log', 'past', 'weight', 'people', 'exercises'];

if ($pdo && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = post('action');
    $returnHash = in_array(post('return_hash'), $returnWhitelist, true) ? post('return_hash') : 'today';
    try {
        if (!hash_equals($_SESSION['csrf'], (string)($_POST['csrf'] ?? ''))) {
            throw new RuntimeException('This form expired. Reload the page and try again.');
        }

        if ($action === 'save_user') {
            $id = post('id');
            $values = [post('first_name'), post('last_name'), post('dob'), post('phone'), post('email'), post('start_date'), post('address'), post('height_inches')];
            if (in_array('', $values, true)) throw new RuntimeException('Fill in every field.');
            if (!is_numeric(post('height_inches'))) throw new RuntimeException('Height should be a number of inches.');
            if ($id === '') {
                $pdo->prepare('INSERT INTO Users (first_name,last_name,dob,phone,email,start_date,address,height_inches) VALUES (?,?,?,?,?,?,?,?)')->execute($values);
                $personId = (int)$pdo->lastInsertId();
                go(['hash' => 'people'], 'Added ' . post('first_name') . '.');
            }
            $pdo->prepare('UPDATE Users SET first_name=?,last_name=?,dob=?,phone=?,email=?,start_date=?,address=?,height_inches=? WHERE id=?')->execute([...$values, (int)$id]);
            $personId = (int)$id;
            go(['hash' => 'people'], 'Saved ' . post('first_name') . "'s details.");
        }

        if ($action === 'delete_user') {
            $id = (int)post('id');
            $pdo->prepare('DELETE FROM Users WHERE id=?')->execute([$id]);
            if ($personId === $id) $personId = 0;
            go(['hash' => 'people'], 'Removed them, and the workouts and weigh-ins that belonged to them.');
        }

        if ($action === 'start_now') {
            $userId = (int)post('user_id');
            if ($userId < 1) throw new RuntimeException('Choose who is working out.');
            $pdo->prepare('CALL start_session(?, @new_session)')->execute([$userId]);
            $selectedSessionId = (int)$pdo->query('SELECT @new_session')->fetchColumn();
            $personId = $userId;
            unset($_SESSION['last_set']);
            go(['hash' => 'log'], 'Workout started. Log the first set whenever you are ready.');
        }

        if ($action === 'end_now') {
            $sessionId = (int)post('session_id');
            $countStmt = $pdo->prepare('SELECT COUNT(*) FROM Session_Sets WHERE session_id=?');
            $countStmt->execute([$sessionId]);
            if ((int)$countStmt->fetchColumn() < 1) {
                $drop = $pdo->prepare("DELETE FROM Sessions WHERE session_id=? AND session_end IS NULL AND session_status='Active'");
                $drop->execute([$sessionId]);
                if ($drop->rowCount() < 1) throw new RuntimeException('That workout is not open.');
                if ($selectedSessionId === $sessionId) $selectedSessionId = 0;
                if ((int)($_SESSION['last_set']['session_id'] ?? 0) === $sessionId) unset($_SESSION['last_set']);
                go(['hash' => 'today'], 'No volume within session. Session not logged.');
            }
            $pdo->prepare('CALL end_session(?)')->execute([$sessionId]);
            if ($selectedSessionId === $sessionId) $selectedSessionId = 0;
            if ((int)($_SESSION['last_set']['session_id'] ?? 0) === $sessionId) unset($_SESSION['last_set']);
            go(['hash' => 'today'], 'Workout finished.');
        }

        if ($action === 'add_set') {
            $sessionId = (int)post('session_id');
            $exerciseId = (int)post('exercise_id');
            if ($sessionId < 1 || $exerciseId < 1) throw new RuntimeException('Choose a workout and an exercise.');
            if (!is_numeric(post('weight')) || !ctype_digit(post('reps'))) throw new RuntimeException('Enter a weight and a whole number of reps.');
            $entered = (float)post('weight');
            if ($entered < 0 || $entered > 2000) throw new RuntimeException('Weight needs to be between 0 and 2,000 lb.');
            if ((int)post('reps') < 1 || (int)post('reps') > 1000) throw new RuntimeException('Reps need to be between 1 and 1,000.');
            $load = loadForSet($pdo, $sessionId, $exerciseId, $entered);
            if ($load['weight'] > 2000) throw new RuntimeException('That comes out over 2,000 lb once body weight is included.');
            $pdo->prepare('CALL add_set(?,?,?,?,@new_set)')->execute([$sessionId, $exerciseId, $load['weight'], (int)post('reps')]);
            $pdo->query('SELECT @new_set')->fetchColumn();
            $lookup = $pdo->prepare('SELECT exercise_name FROM Exercises WHERE exercise_id=?');
            $lookup->execute([$exerciseId]);
            $exerciseName = (string)$lookup->fetchColumn();
            $selectedSessionId = $sessionId;
            $_SESSION['last_set'] = [
                'session_id' => $sessionId,
                'exercise_id' => $exerciseId,
                'weight' => post('weight'),
                'reps' => post('reps'),
            ];
            $notice = 'Logged ' . fmtNum((float)$load['weight']) . ' lb × ' . (int)post('reps');
            if ($exerciseName !== '') $notice .= ' on ' . $exerciseName;
            if ($load['body'] !== null && $load['body'] > 0) {
                $notice .= ' (' . fmtNum((float)$load['body']) . ' lb body weight';
                if ($entered > 0) $notice .= ' + ' . fmtNum($entered) . ' lb added';
                $notice .= ')';
            }
            go(['hash' => 'log'], $notice . '.');
        }

        if ($action === 'update_set') {
            if (!is_numeric(post('weight')) || !ctype_digit(post('reps'))) throw new RuntimeException('Enter a weight and a whole number of reps.');
            if ((float)post('weight') < 0 || (float)post('weight') > 2000) throw new RuntimeException('Weight needs to be between 0 and 2,000 lb.');
            if ((int)post('reps') < 1 || (int)post('reps') > 1000) throw new RuntimeException('Reps need to be between 1 and 1,000.');
            $pdo->prepare('CALL update_set(?,?,?)')->execute([(int)post('set_id'), post('weight'), (int)post('reps')]);
            go(['hash' => $returnHash === 'past' ? 'past' : 'log'], 'Saved those changes.');
        }

        if ($action === 'delete_set') {
            $pdo->prepare('CALL delete_set(?)')->execute([(int)post('set_id')]);
            go(['hash' => $returnHash === 'past' ? 'past' : 'log'], 'Removed that set.');
        }

        if ($action === 'log_weight') {
            $userId = (int)post('user_id');
            if ($userId < 1) throw new RuntimeException('Choose a person first.');
            if (!is_numeric(post('weight'))) throw new RuntimeException('Enter a weight in pounds.');
            $pounds = (float)post('weight');
            if ($pounds < 1 || $pounds > 1500) throw new RuntimeException('Enter a weight between 1 and 1,500 lb.');
            $when = null;
            if (post('weighed_at') !== '') {
                $dt = date_create(post('weighed_at'));
                if (!$dt) throw new RuntimeException('That date and time does not look right.');
                $when = $dt->format('Y-m-d H:i:s');
            }
            $pdo->prepare('CALL log_bodyweight(?,?,?,@new_record)')->execute([$userId, post('weight'), $when]);
            $pdo->query('SELECT @new_record')->fetchColumn();
            $personId = $userId;
            go(['hash' => 'weight'], 'Weigh-in saved.');
        }

        if ($action === 'delete_weight') {
            $personId = (int)post('user_id');
            $pdo->prepare('CALL delete_bodyweight(?,?)')->execute([(int)post('record_id'), $personId]);
            go(['hash' => 'weight'], 'Removed that weigh-in.');
        }

        if ($action === 'add_exercise') {
            $name = post('exercise_name');
            if ($name === '') throw new RuntimeException('Give the exercise a name.');
            if (!in_array(post('equipment_type'), EQUIPMENT_TYPES, true)) throw new RuntimeException('Pick a type of equipment.');
            if (!in_array(post('movement_type'), MOVEMENT_TYPES, true)) throw new RuntimeException('Pick whether it is both sides or one side.');
            $desc = post('description');
            $pdo->prepare('INSERT INTO Exercises (exercise_name,equipment_type,movement_type,description) VALUES (?,?,?,?)')
                ->execute([$name, post('equipment_type'), post('movement_type'), $desc === '' ? null : $desc]);
            go(['hash' => 'exercises'], 'Added ' . $name . '.');
        }

        if ($action === 'link_muscle') {
            if (!in_array(post('muscle_role'), MUSCLE_ROLES, true)) throw new RuntimeException('Pick how that muscle is used.');
            $pdo->prepare('INSERT INTO Exercise_Muscles (exercise_id,muscle_id,muscle_role) VALUES (?,?,?) ON DUPLICATE KEY UPDATE muscle_role=VALUES(muscle_role)')
                ->execute([(int)post('exercise_id'), (int)post('muscle_id'), post('muscle_role')]);
            go(['hash' => 'exercises'], 'Saved that muscle.');
        }

        if ($action === 'unlink_muscle') {
            $stmt = $pdo->prepare('DELETE FROM Exercise_Muscles WHERE exercise_id=? AND muscle_id=?');
            $stmt->execute([(int)post('exercise_id'), (int)post('muscle_id')]);
            if ($stmt->rowCount() < 1) throw new RuntimeException('Those two were not linked.');
            go(['hash' => 'exercises'], 'Removed that muscle from the exercise.');
        }

        throw new RuntimeException('That action is not recognized.');
    } catch (Throwable $exception) {
        $message = friendlyError($exception);
        $keep = in_array($action, ['save_user', 'add_set', 'log_weight', 'add_exercise'], true) ? $_POST : null;
        $extra = ['hash' => match ($action) {
            'save_user', 'delete_user' => 'people',
            'log_weight', 'delete_weight' => 'weight',
            'add_exercise', 'link_muscle', 'unlink_muscle' => 'exercises',
            'add_set', 'update_set', 'delete_set' => $returnHash === 'past' ? 'past' : 'log',
            'end_now', 'start_now' => 'today',
            default => 'today',
        }];
        if ($action === 'save_user' && post('id') !== '') $extra['edit'] = (int)post('id');
        go($extra, '', $message, $keep);
    }
}

$notice = (string)($_SESSION['notice'] ?? '');
$error = $error !== '' ? $error : (string)($_SESSION['error'] ?? '');
$old = is_array($_SESSION['old'] ?? null) ? $_SESSION['old'] : [];
unset($_SESSION['notice'], $_SESSION['error'], $_SESSION['old']);

$users = $exercises = $library = $muscles = $openSessions = $historyRows = [];
$historyCount = 0;
$historyPages = 1;
$currentSets = $pastSets = $weighIns = $records = $progressRows = $muscleRows = [];
$currentSession = $pastSession = $summary = $focused = null;
$lastHints = [];
$prByName = [];

if ($pdo) {
    try {
        $users = $pdo->query('SELECT u.id,u.first_name,u.last_name,u.dob,u.phone,u.email,u.start_date,u.address,u.height_inches, age(u.dob) AS age, latest_bodyweight(u.id) AS latest_weight, bmi(latest_bodyweight(u.id), u.height_inches) AS bmi FROM Users u ORDER BY u.last_name, u.first_name, u.id')->fetchAll();
        foreach ($users as $user) {
            if ((int)$user['id'] === $personId) { $focused = $user; break; }
        }
        if ($personId > 0 && !$focused) {
            $personId = 0;
            $_SESSION['person_id'] = 0;
        } elseif ($personId === 0 && count($users) === 1) {
            $personId = (int)$users[0]['id'];
            $focused = $users[0];
            $_SESSION['person_id'] = $personId;
        }

        $exercises = $pdo->query('SELECT exercise_id, exercise_name, equipment_type FROM Exercises ORDER BY exercise_name')->fetchAll();
        $library = $pdo->query('SELECT * FROM exercise_library ORDER BY exercise_name')->fetchAll();
        $muscles = $pdo->query('SELECT muscle_id, muscle_name, common_name, body_region FROM Muscles ORDER BY body_region, muscle_name')->fetchAll();
        $openSessions = $pdo->query("SELECT * FROM session_summary WHERE session_end IS NULL AND session_status='Active' ORDER BY session_start DESC")->fetchAll();

        $historyWhere = 'FROM session_summary WHERE session_end IS NOT NULL';
        if ($personId > 0) {
            $stmt = $pdo->prepare('SELECT COUNT(*) ' . $historyWhere . ' AND user_id=?');
            $stmt->execute([$personId]);
            $historyCount = (int)$stmt->fetchColumn();
        } else {
            $historyCount = (int)$pdo->query('SELECT COUNT(*) ' . $historyWhere)->fetchColumn();
        }
        $historyPages = max(1, (int)ceil($historyCount / 10));
        if ($historyPage > $historyPages) $historyPage = $historyPages;
        $historyOffset = ($historyPage - 1) * 10;
        if ($personId > 0) {
            $stmt = $pdo->prepare('SELECT * ' . $historyWhere . ' AND user_id=? ORDER BY session_start DESC LIMIT 10 OFFSET ' . $historyOffset);
            $stmt->execute([$personId]);
            $historyRows = $stmt->fetchAll();
        } else {
            $historyRows = $pdo->query('SELECT * ' . $historyWhere . ' ORDER BY session_start DESC LIMIT 10 OFFSET ' . $historyOffset)->fetchAll();
        }
        $historyRows = array_values(array_filter(
            $historyRows,
            fn(array $session): bool => ($session['session_end'] ?? null) !== null && ($personId === 0 || (int)$session['user_id'] === $personId)
        ));

        if ($selectedSessionId > 0) {
            foreach ($openSessions as $openSession) {
                if ((int)$openSession['session_id'] !== $selectedSessionId) continue;
                if ($personId === 0 || (int)$openSession['user_id'] === $personId) $currentSession = $openSession;
                break;
            }
        }
        if (!$currentSession && $personId > 0) {
            foreach ($openSessions as $openSession) {
                if ((int)$openSession['user_id'] === $personId) {
                    $currentSession = $openSession;
                    $selectedSessionId = (int)$openSession['session_id'];
                    break;
                }
            }
        }
        if (!$currentSession) $selectedSessionId = 0;

        $setSql = 'SELECT ss.set_id, ss.session_id, ss.set_number, ss.weight, ss.reps, ss.submitted_at, e.exercise_name
                   FROM Session_Sets ss JOIN Exercises e ON e.exercise_id = ss.exercise_id
                   WHERE ss.session_id=? ORDER BY ss.submitted_at, ss.set_id';
        if ($currentSession) {
            $stmt = $pdo->prepare($setSql);
            $stmt->execute([$currentSession['session_id']]);
            $currentSets = $stmt->fetchAll();
        }
        if ($pastSessionId > 0) {
            $stmt = $pdo->prepare("SELECT * FROM session_summary WHERE session_id=? AND session_end IS NOT NULL AND session_status='Completed'");
            $stmt->execute([$pastSessionId]);
            $pastSession = $stmt->fetch() ?: null;
            if ($pastSession && $personId > 0 && (int)$pastSession['user_id'] !== $personId) $pastSession = null;
            if ($pastSession) {
                $stmt = $pdo->prepare($setSql);
                $stmt->execute([$pastSessionId]);
                $pastSets = $stmt->fetchAll();
            } else {
                $pastSessionId = 0;
            }
        }

        if ($personId > 0) {
            $stmt = $pdo->prepare('CALL user_summary(?)');
            $stmt->execute([$personId]);
            $summary = $stmt->fetch() ?: null;
            $stmt->closeCursor();

            $stmt = $pdo->prepare('SELECT record_id AS id, recorded_at AS d, weight_pounds AS w FROM Bodyweight_History WHERE user_id=? ORDER BY recorded_at, record_id');
            $stmt->execute([$personId]);
            $weighIns = $stmt->fetchAll();

            $stmt = $pdo->prepare('SELECT * FROM personal_records WHERE user_id=? ORDER BY exercise_name');
            $stmt->execute([$personId]);
            $records = $stmt->fetchAll();
            foreach ($records as $record) $prByName[(string)$record['exercise_name']] = fmtNum((float)$record['max_weight']);

            if ($progressExerciseId > 0) {
                $stmt = $pdo->prepare('CALL exercise_progress(?,?)');
                $stmt->execute([$personId, $progressExerciseId]);
                $progressRows = $stmt->fetchAll();
                $stmt->closeCursor();
            }

            $stmt = $pdo->prepare('CALL muscle_volume(?,?)');
            $stmt->execute([$personId, $muscleDays]);
            $muscleRows = $stmt->fetchAll();
            $stmt->closeCursor();
        }

        $hintUserId = $currentSession ? (int)($currentSession['user_id'] ?? 0) : 0;
        if ($hintUserId > 0) {
            try {
                $stmt = $pdo->prepare(
                    'SELECT exercise_id, exercise_name, weight, reps, set_number, session_start
                     FROM (
                         SELECT ss.exercise_id, e.exercise_name, ss.weight, ss.reps, ss.set_number, s.session_start,
                                DENSE_RANK() OVER (PARTITION BY ss.exercise_id ORDER BY s.session_start DESC, s.session_id DESC) AS rk
                         FROM Session_Sets ss
                         JOIN Sessions s ON s.session_id = ss.session_id
                         JOIN Exercises e ON e.exercise_id = ss.exercise_id
                         WHERE s.user_id = ? AND s.session_id <> ?
                     ) recent
                     WHERE rk = 1
                     ORDER BY exercise_id, set_number'
                );
                $stmt->execute([$hintUserId, (int)$currentSession['session_id']]);
                $groupedHints = [];
                foreach ($stmt->fetchAll() as $row) $groupedHints[(int)$row['exercise_id']][] = $row;
                foreach ($groupedHints as $exerciseId => $hintSets) {
                    $best = $hintSets[0];
                    foreach ($hintSets as $hintSet) {
                        $heavier = (float)$hintSet['weight'] > (float)$best['weight'];
                        $sameWeightMoreReps = (float)$hintSet['weight'] === (float)$best['weight'] && (int)$hintSet['reps'] > (int)$best['reps'];
                        if ($heavier || $sameWeightMoreReps) $best = $hintSet;
                    }
                    $when = fmtDate($hintSets[0]['session_start'], false);
                    $bestText = fmtNum((float)$best['weight']) . ' lb × ' . (int)$best['reps'];
                    $text = count($hintSets) === 1
                        ? 'Last time (' . $when . '): ' . $bestText . '.'
                        : 'Last time (' . $when . '): ' . plural(count($hintSets), 'set') . ', best ' . $bestText . '.';
                    $hintName = (string)$hintSets[0]['exercise_name'];
                    if ($personId === $hintUserId && isset($prByName[$hintName]) && (float)$prByName[$hintName] > 0) {
                        $text .= ' Heaviest logged is ' . $prByName[$hintName] . ' lb.';
                    }
                    $lastHints[$exerciseId] = $text;
                }
            } catch (PDOException $exception) {
                $lastHints = [];
            }
        }
    } catch (PDOException $exception) {
        $error = 'Connected, but the data did not load. ' . friendlyError($exception);
    }
}

$editUser = null;
if ($pdo && isset($_GET['edit']) && ctype_digit((string)$_GET['edit']) && (int)$_GET['edit'] > 0) {
    try {
        $stmt = $pdo->prepare('SELECT * FROM Users WHERE id=?');
        $stmt->execute([(int)$_GET['edit']]);
        $editUser = $stmt->fetch() ?: null;
        if (!$editUser && $error === '') $error = 'That person was not found.';
    } catch (PDOException $exception) { /* The banner already explains a broken database. */ }
}

$csrf = (string)$_SESSION['csrf'];
$oldAction = (string)($old['action'] ?? '');
$busyUsers = [];
foreach ($openSessions as $openSession) $busyUsers[(int)$openSession['user_id']] = (string)$openSession['user_name'];
$freeUsers = array_values(array_filter($users, fn(array $user): bool => !isset($busyUsers[(int)$user['id']])));
$otherOpen = array_values(array_filter(
    $openSessions,
    fn(array $session): bool =>
        ($personId === 0 || (int)$session['user_id'] === $personId)
        && (!$currentSession || (int)$session['session_id'] !== (int)$currentSession['session_id'])
));
$formUser = $editUser ?: [];
if ($oldAction === 'save_user') $formUser = array_merge($formUser, $old);
$showUserForm = !$users || $editUser || $oldAction === 'save_user';
$bannerKind = $error !== '' ? 'error' : ($notice !== '' && str_starts_with($notice, 'Logged ') ? 'logged' : ($notice !== '' ? 'ok' : ''));
?>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Workout log</title>
  <style>
    body { font: 17px/1.5 Georgia, "Iowan Old Style", Palatino, serif; color: #1c1c1c; background: #fff; max-width: 44rem; margin: 1.5rem auto 4rem; padding: 0 1rem; }
    h1 { font-weight: normal; font-size: 2rem; margin: 0 0 0.2rem; }
    h2 { font-weight: normal; font-size: 1.45rem; margin: 2rem 0 0.6rem; padding-top: 1.2rem; border-top: 1px solid #ccc; }
    summary { cursor: pointer; }
    details.fold { margin: 2rem 0 0.6rem; padding-top: 1.2rem; border-top: 1px solid #ccc; }
    details.fold > summary { font-size: 1.45rem; font-weight: normal; }
    h3 { font-weight: normal; font-size: 1.15rem; margin: 1.2rem 0 0.3rem; }
    a { color: inherit; }
    p { margin: 0.6rem 0; }
    nav a { margin-right: 1rem; }
    .note { color: #555; }
    .banner { position: sticky; top: 0; background: #fff; padding: 0.45rem 0; border-bottom: 1px solid #ccc; z-index: 2; }
    .banner.error { color: #7a1f1f; border-color: #7a1f1f; }
    label { display: block; margin: 0.55rem 0; }
    input, select, textarea { font: inherit; width: 100%; box-sizing: border-box; padding: 0.35rem 0.45rem; border: 1px solid #999; background: #fff; color: inherit; }
    button, .btn { font: inherit; background: #fff; color: inherit; border: 1px solid #777; border-radius: 3px; padding: 0.35rem 0.7rem; cursor: pointer; }
    button.text { border: 0; background: none; padding: 0; text-decoration: underline; }
    button.danger { color: #7a1f1f; border-color: #7a1f1f; }
    .who { display: flex; gap: 0.6rem; align-items: end; }
    .who label { flex: 1; margin: 0; }
    .two { display: grid; grid-template-columns: 1fr 1fr; gap: 0 1rem; }
    .three { display: grid; grid-template-columns: 2fr 1fr 1fr; gap: 0 0.8rem; }
    .actions a, .actions form { margin-right: 0.9rem; }
    form.inline, .actions form { display: inline; }
    ul.plain { list-style: none; padding: 0; margin: 0.4rem 0; }
    ul.plain li { padding: 0.45rem 0; border-bottom: 1px solid #e6e6e6; }
    ol.sets { padding-left: 1.2rem; }
    ol.sets li { display: flex; flex-wrap: wrap; gap: 0.45rem 0.7rem; align-items: center; margin: 0.35rem 0; }
    .set-line { display: flex; flex-wrap: wrap; gap: 0.35rem 0.45rem; align-items: center; }
    .set-line input { width: 5rem; }
    table { border-collapse: collapse; width: 100%; margin: 0.4rem 0 1rem; }
    th, td { text-align: left; padding: 0.35rem 0.45rem 0.35rem 0; border-bottom: 1px solid #e6e6e6; vertical-align: baseline; font-weight: normal; }
    .table-wrap { overflow-x: auto; }
    article { padding: 0.35rem 0 0.8rem; border-bottom: 1px solid #eee; }
    #today, #log, #past, #weight, #people, #exercises { scroll-margin-top: 3rem; }
    :focus-visible { outline: 2px solid #222; outline-offset: 2px; }
    @media (max-width: 640px) { .two, .three { grid-template-columns: 1fr; } }
  </style>
</head>
<body>
<?php if ($bannerKind !== ''): ?><p class="banner <?= $bannerKind === 'error' ? 'error' : '' ?>" data-banner="<?= e($bannerKind) ?>" role="status"><?= e($error !== '' ? $error : $notice) ?></p><?php endif; ?>

<header>
  <h1>Workout log</h1>
  <p class="note"><?= e(date('l, F j')) ?></p>
  <nav>
    <a href="#today">Today</a>
    <a href="#past">Past workouts</a>
    <a href="#weight">Weight</a>
    <a href="#people">People</a>
    <a href="#exercises">Exercises</a>
  </nav>
</header>

<?php if (!$pdo): ?>
<section>
  <h2>The database is not connected</h2>
  <p>Start MySQL in XAMPP and make sure Workout_Database is there, then reload this page. If the login is not root with a blank password, change it at the top of index.php.</p>
</section>
<?php else: ?>

<section id="today">
  <h2>Today</h2>
  <?php if ($users): ?>
  <form method="get" id="who-form" class="who" action="index.php">
    <?php if ($progressExerciseId > 0): ?><input type="hidden" name="exercise" value="<?= e($progressExerciseId) ?>"><?php endif; ?>
    <?php if ($muscleDays): ?><input type="hidden" name="days" value="<?= e($muscleDays) ?>"><?php endif; ?>
    <label>Looking at
      <select name="person" id="who-person" autocomplete="off">
        <?php if (count($users) > 1): ?><option value="">Everyone</option><?php endif; ?>
        <?php foreach ($users as $user): ?>
          <option value="<?= e($user['id']) ?>"<?= (int)$user['id'] === $personId ? ' selected' : '' ?>><?= e($user['first_name'] . ' ' . $user['last_name']) ?></option>
        <?php endforeach; ?>
      </select>
    </label>
    <button>Show</button>
  </form>
  <?php endif; ?>

  <?php if ($currentSession): ?>
  <div id="log">
    <p><?= e($currentSession['user_name']) ?> started this workout <?= e(fmtDate($currentSession['session_start'])) ?>. It has been going <span class="running" data-start="<?= e(isoLocal($currentSession['session_start'])) ?>"><?= e(fmtMinutes((int)$currentSession['duration_minutes'])) ?></span>.</p>
    <?php
      $oldSet = $oldAction === 'add_set' ? $old : [];
      $repeating = false;
      $preEx = 0; $preW = ''; $preR = '';
      $logBody = null;
      foreach ($users as $user) {
          if ((int)$user['id'] === (int)$currentSession['user_id']) {
              $logBody = $user['latest_weight'] !== null ? (float)$user['latest_weight'] : 0.0;
              break;
          }
      }
      $lastSet = $_SESSION['last_set'] ?? null;
      if ($oldSet) {
          $preEx = (int)($oldSet['exercise_id'] ?? 0);
          $preW = (string)($oldSet['weight'] ?? '');
          $preR = (string)($oldSet['reps'] ?? '');
      } elseif (is_array($lastSet) && (int)($lastSet['session_id'] ?? 0) === (int)$currentSession['session_id']) {
          $preEx = (int)$lastSet['exercise_id'];
          $preW = (string)$lastSet['weight'];
          $preR = (string)$lastSet['reps'];
          $repeating = $preEx > 0;
      }
    ?>
    <?php if (!$exercises): ?>
      <p>Add an exercise before logging a set. <a href="#exercises">Add one</a>.</p>
    <?php else: ?>
      <form method="post" <?= $oldSet ? 'data-old="1"' : '' ?>>
        <?= fields($csrf, ['action' => 'add_set', 'session_id' => (int)$currentSession['session_id'], 'return_hash' => 'log']) ?>
        <label>Find an exercise
          <input type="search" id="exercise-filter" placeholder="Type a name, such as bench or squat" autocomplete="off">
        </label>
        <div class="three">
          <label>Exercise
            <select name="exercise_id" id="exercise-pick" required>
              <option value="">Choose an exercise</option>
              <?php foreach ($exercises as $exercise): ?>
                <option value="<?= e($exercise['exercise_id']) ?>" data-equipment="<?= e($exercise['equipment_type']) ?>"<?= $preEx === (int)$exercise['exercise_id'] ? ' selected' : '' ?>><?= e($exercise['exercise_name'] . ' (' . strtolower((string)$exercise['equipment_type']) . ')') ?></option>
              <?php endforeach; ?>
            </select>
          </label>
          <label><span id="weight-label-text">Weight (lb)</span>
            <input id="set-weight" type="number" name="weight" min="0" max="2000" step="0.01" required value="<?= e($preW) ?>" inputmode="decimal" placeholder="0 if none">
          </label>
          <label>Reps
            <input type="number" name="reps" min="1" max="1000" step="1" required value="<?= e($preR) ?>" inputmode="numeric">
          </label>
        </div>
        <p><button id="add-set">Add set</button> <?php if ($repeating): ?><span class="note">Last set is filled in. Press Enter to log it again.</span><?php endif; ?></p>
        <p id="bodyweight-note" class="note" data-body="<?= e($logBody !== null ? fmtNum($logBody) : '') ?>"></p>
        <p id="last-time" class="note"></p>
      </form>
      <p>Rest
        <button type="button" data-rest="60">1 min</button>
        <button type="button" data-rest="90">1:30</button>
        <button type="button" data-rest="120">2 min</button>
        <button type="button" data-rest="180">3 min</button>
        <button type="button" id="rest-stop" class="text">Stop</button>
        <span id="rest-left"></span>
      </p>
    <?php endif; ?>

    <h3>This workout <span class="note"><?= e(plural((int)$currentSession['total_sets'], 'set')) ?> · <?= e(number_format((float)$currentSession['total_volume'], 0)) ?> lb lifted</span></h3>
    <?php renderSets($currentSets, $csrf, 'log', 'Nothing logged yet.'); ?>
    <form method="post" data-confirm="<?= (int)$currentSession['total_sets'] < 1 ? 'No sets were logged. Throw this workout out?' : 'End this workout?' ?>">
      <?= fields($csrf, ['action' => 'end_now', 'session_id' => (int)$currentSession['session_id'], 'return_hash' => 'today']) ?>
      <p><button class="danger">End workout</button></p>
    </form>
    <p class="note">A workout has to end within 12 hours.</p>
  </div>
  <?php elseif (!$users): ?>
    <p>Add yourself under <a href="#people">People</a>, then come back and start a workout.</p>
  <?php endif; ?>

  <?php
    $startList = $freeUsers;
    if ($personId > 0) $startList = array_values(array_filter($freeUsers, fn(array $user): bool => (int)$user['id'] === $personId));
    $showStart = $startList && ($personId === 0 || !$currentSession);
  ?>
  <?php if ($showStart && count($startList) === 1): ?>
    <form method="post">
      <?= fields($csrf, ['action' => 'start_now', 'user_id' => (int)$startList[0]['id'], 'return_hash' => 'log']) ?>
      <p><button>Start a workout<?= $personId ? '' : ' for ' . e($startList[0]['first_name']) ?></button></p>
    </form>
  <?php elseif ($showStart): ?>
    <form method="post">
      <?= fields($csrf, ['action' => 'start_now', 'return_hash' => 'log']) ?>
      <label>Who is working out
        <select name="user_id" required>
          <option value="">Choose someone</option>
          <?php foreach ($startList as $user): ?><option value="<?= e($user['id']) ?>"><?= e($user['first_name'] . ' ' . $user['last_name']) ?></option><?php endforeach; ?>
        </select>
      </label>
      <p><button>Start a workout</button></p>
    </form>
  <?php endif; ?>
  <?php if ($showStart): ?>
    <p class="note">Each person can have one workout open. A workout cannot run longer than 12 hours.</p>
  <?php endif; ?>

  <?php if ($otherOpen): ?>
    <h3><?= $currentSession ? 'Also open' : 'Open workouts' ?></h3>
    <ul class="plain">
      <?php foreach ($otherOpen as $session): ?>
        <li>
          <a href="<?= e(pageUrl(['session_id' => (int)$session['session_id'], 'person' => (int)$session['user_id'], 'hash' => 'log'])) ?>"><?= e($session['user_name']) ?></a>
          — started <?= e(fmtDate($session['session_start'])) ?>, <?= e(plural((int)$session['total_sets'], 'set')) ?>
          <form method="post" class="inline" data-confirm="<?= (int)$session['total_sets'] < 1 ? 'No sets were logged. Throw this workout out?' : 'End this workout?' ?>">
            <?= fields($csrf, ['action' => 'end_now', 'session_id' => (int)$session['session_id'], 'return_hash' => 'today']) ?>
            <button class="text">End</button>
          </form>
        </li>
      <?php endforeach; ?>
    </ul>
  <?php endif; ?>
</section>

<section id="past">
  <h2>Past workouts<?php if ($focused): ?> for <?= e($focused['first_name'] . ' ' . $focused['last_name']) ?><?php endif; ?></h2>
  <?php if (!$historyRows): ?>
    <p class="note"><?= $focused ? e($focused['first_name']) . ' has no finished workouts yet.' : 'No finished workouts yet.' ?></p>
  <?php else: ?>
    <ul class="plain">
      <?php foreach ($historyRows as $session):
        if ($personId > 0 && (int)$session['user_id'] !== $personId) continue;
        if (($session['session_end'] ?? null) === null) continue;
        $href = pageUrl(['past' => (int)$session['session_id'], 'hash' => 'review']);
        $selected = $pastSessionId === (int)$session['session_id'];
      ?>
        <li>
          <a href="<?= e($href) ?>"><?= e(fmtDate($session['session_start'])) ?></a>
          <?php if ($personId === 0): ?>— <?= e($session['user_name']) ?><?php endif; ?>
          — <?= e(fmtMinutes((int)$session['duration_minutes'])) ?>
          <?php if ((int)($session['exercises_done'] ?? 0) > 0): ?> — <?= e(plural((int)$session['exercises_done'], 'exercise')) ?><?php endif; ?>
          — <?= e(plural((int)$session['total_sets'], 'set')) ?>
          <?php if ($selected): ?> <span class="note">(open below)</span><?php endif; ?>
        </li>
      <?php endforeach; ?>
    </ul>
    <?php if ($historyPages > 1): ?>
      <p class="note">
        <?php if ($historyPage > 1): ?><a href="<?= e(pageUrl(['page' => $historyPage > 2 ? $historyPage - 1 : '', 'hash' => 'past'])) ?>">Previous</a><?php endif; ?>
        Page <?= e((string)$historyPage) ?> of <?= e((string)$historyPages) ?>
        <?php if ($historyPage < $historyPages): ?><a href="<?= e(pageUrl(['page' => $historyPage + 1, 'hash' => 'past'])) ?>">Next</a><?php endif; ?>
      </p>
    <?php endif; ?>
  <?php endif; ?>

  <?php if ($pastSessionId > 0): ?>
    <div id="review">
      <?php if ($pastSession): ?>
        <h3><?= e($pastSession['user_name']) ?>, <?= e(fmtDate($pastSession['session_start'], false)) ?></h3>
        <p class="note"><?= e(fmtDate($pastSession['session_start'])) ?> to <?= e(fmtDate($pastSession['session_end'])) ?> (<?= e(fmtMinutes((int)$pastSession['duration_minutes'])) ?>). <?= e(plural((int)$pastSession['total_sets'], 'set')) ?>, <?= e(number_format((float)$pastSession['total_volume'], 0)) ?> lb lifted.</p>
        <p class="note">Change a number if you typed it wrong.</p>
        <?php renderSets($pastSets, $csrf, 'past', 'No sets were logged in this workout.'); ?>
      <?php else: ?>
        <p class="note">That finished workout was not found. If it is still open, it is listed under Today.</p>
      <?php endif; ?>
    </div>
  <?php endif; ?>
</section>

<section id="weight">
  <h2>Weight and lifts</h2>
  <?php if (!$users): ?>
    <p class="note">Add a person first.</p>
  <?php elseif ($personId < 1 || !$summary): ?>
    <p class="note">Choose a person at the top to see their weight, best lifts, and which muscles they have been using.</p>
  <?php else:
    $start = $summary['starting_weight'] !== null ? (float)$summary['starting_weight'] : null;
    $latest = $summary['latest_weight'] !== null ? (float)$summary['latest_weight'] : null;
    $delta = ($start !== null && $latest !== null) ? $latest - $start : null;
    $latestWhen = $weighIns ? fmtDate($weighIns[array_key_last($weighIns)]['d'], false) : '';
    $points = [];
    foreach ($weighIns as $row) {
        $ts = strtotime((string)$row['d']);
        if ($ts !== false) $points[] = ['ts' => $ts, 'w' => (float)$row['w'], 'label' => fmtDate($row['d'])];
    }
    $minutes = (int)$summary['total_minutes'];
  ?>
    <p>
      <?= e($summary['full_name']) ?> is <?= e($summary['age']) ?> and <?= e(fmtHeight((float)$summary['height_inches'])) ?>.
      <?php if ($latest !== null): ?>
        Latest weight is <?= e(fmtNum($latest)) ?> lb<?= $latestWhen !== '' ? ' as of ' . e($latestWhen) : '' ?>.
        <?php if ($delta !== null && abs($delta) >= 0.05): ?>
          That is <?= $delta < 0 ? 'down' : 'up' ?> <?= e(fmtNum(abs($delta))) ?> lb from the first weigh-in of <?= e(fmtNum($start)) ?> lb.
        <?php elseif ($delta !== null): ?>
          Same as the first weigh-in.
        <?php endif; ?>
      <?php else: ?>
        No weigh-ins yet.
      <?php endif; ?>
      <?php if ($summary['bmi'] !== null): ?>
        BMI is <?= e($summary['bmi']) ?><?= $summary['bmi_category'] ? ' (' . e($summary['bmi_category']) . ')' : '' ?>.
      <?php endif; ?>
      <?php if ((int)$summary['completed_sessions'] > 0 || $minutes > 0 || (float)$summary['total_volume'] > 0): ?>
        <?= e(plural((int)$summary['completed_sessions'], 'workout')) ?> finished, <?= $minutes < 1 ? 'no training time logged' : e(fmtMinutes($minutes)) . ' trained' ?>, <?= e(number_format((float)$summary['total_volume'], 0)) ?> lb lifted.
      <?php endif; ?>
      <?php if ($summary['last_workout'] !== null): ?> Last workout was <?= e(fmtDate($summary['last_workout'], false)) ?>.<?php endif; ?>
    </p>

    <h3>Log a weigh-in</h3>
    <form method="post" <?= $oldAction === 'log_weight' ? 'data-old="1"' : '' ?>>
      <?= fields($csrf, ['action' => 'log_weight', 'user_id' => $personId, 'return_hash' => 'weight']) ?>
      <div class="two">
        <label>Weight (lb)
          <input type="number" name="weight" min="1" max="1500" step="0.1" required value="<?= e($oldAction === 'log_weight' ? ($old['weight'] ?? '') : '') ?>" inputmode="decimal">
        </label>
        <label>When <span class="note">(leave blank for right now)</span>
          <input type="datetime-local" name="weighed_at" max="<?= e(date('Y-m-d\TH:i')) ?>" value="<?= e($oldAction === 'log_weight' ? ($old['weighed_at'] ?? '') : '') ?>">
        </label>
      </div>
      <p><button>Save weigh-in</button></p>
    </form>

    <h3>Weight over time</h3>
    <?php if (!$points): ?>
      <p class="note">No weigh-ins yet.</p>
    <?php else: ?>
      <div class="chart"><?= lineChartSvg($points, 'Weight in pounds') ?></div>
      <details>
        <summary>All <?= e(plural(count($points), 'weigh-in')) ?></summary>
        <div class="table-wrap">
          <table>
            <thead><tr><th>When</th><th>Weight</th><th></th></tr></thead>
            <tbody>
              <?php foreach (array_reverse($weighIns) as $row): ?>
                <tr>
                  <td><?= e(fmtDate($row['d'])) ?></td>
                  <td><?= e(fmtNum((float)$row['w'])) ?> lb</td>
                  <td>
                    <form method="post" data-confirm="Remove this weigh-in?">
                      <?= fields($csrf, ['action' => 'delete_weight', 'record_id' => (int)$row['id'], 'user_id' => $personId, 'return_hash' => 'weight']) ?>
                      <button class="text">Remove</button>
                    </form>
                  </td>
                </tr>
              <?php endforeach; ?>
            </tbody>
          </table>
        </div>
      </details>
    <?php endif; ?>

    <h3>Best lifts</h3>
    <?php if (!$records): ?>
      <p class="note">No sets logged yet.</p>
    <?php else: ?>
      <div class="table-wrap">
        <table>
          <thead><tr><th>Exercise</th><th>Heaviest</th><th>Most reps</th><th>One-rep estimate</th><th>Times logged</th></tr></thead>
          <tbody>
            <?php foreach ($records as $record): ?>
              <tr>
                <td><?= e($record['exercise_name']) ?></td>
                <td><?= e(fmtNum((float)$record['max_weight'])) ?> lb</td>
                <td><?= e($record['max_reps']) ?></td>
                <td><?= e(fmtNum((float)$record['best_est_1rm'])) ?> lb</td>
                <td><?= e($record['total_sets']) ?></td>
              </tr>
            <?php endforeach; ?>
          </tbody>
        </table>
      </div>
      <p class="note">The one-rep estimate is a rough guess from the weight and reps, not a max you actually tested.</p>
    <?php endif; ?>

    <h3>How one lift is changing</h3>
    <form method="get" action="index.php#weight">
      <?php if ($personId > 0): ?><input type="hidden" name="person" value="<?= e($personId) ?>"><?php endif; ?>
      <?php if ($selectedSessionId > 0): ?><input type="hidden" name="session_id" value="<?= e($selectedSessionId) ?>"><?php endif; ?>
      <?php if ($pastSessionId > 0): ?><input type="hidden" name="past" value="<?= e($pastSessionId) ?>"><?php endif; ?>
      <div class="two">
        <label>Exercise
          <select name="exercise" onchange="this.form.submit()">
            <option value="">Choose an exercise</option>
            <?php foreach ($exercises as $exercise): ?>
              <option value="<?= e($exercise['exercise_id']) ?>"<?= $progressExerciseId === (int)$exercise['exercise_id'] ? ' selected' : '' ?>><?= e($exercise['exercise_name']) ?></option>
            <?php endforeach; ?>
          </select>
        </label>
        <label>Muscles from
          <select name="days" onchange="this.form.submit()">
            <?php foreach (['' => 'All time', '30' => 'The last 30 days', '90' => 'The last 90 days', '365' => 'The last year'] as $value => $label): ?>
              <option value="<?= e($value) ?>"<?= (string)($muscleDays ?? '') === (string)$value ? ' selected' : '' ?>><?= e($label) ?></option>
            <?php endforeach; ?>
          </select>
        </label>
      </div>
      <p><button>Update</button></p>
    </form>

    <?php if ($progressExerciseId > 0): ?>
      <?php if (!$progressRows): ?>
        <p class="note">No sets for that exercise yet.</p>
      <?php else:
        $progressPoints = [];
        foreach ($progressRows as $row) {
            $ts = strtotime((string)$row['session_date']);
            if ($ts !== false) $progressPoints[] = ['ts' => $ts, 'w' => (float)$row['best_est_1rm'], 'label' => fmtDate($row['session_date'])];
        }
        $hasWeight = $progressPoints && max(array_column($progressPoints, 'w')) > 0;
      ?>
        <?php if ($hasWeight): ?>
          <div class="chart"><?= lineChartSvg($progressPoints, 'Estimated one-rep max') ?></div>
        <?php else: ?>
          <p class="note">Every set here was 0 lb, so there is no one-rep chart.</p>
        <?php endif; ?>
        <div class="table-wrap">
          <table>
            <thead><tr><th>When</th><th>Best weight</th><th>One-rep estimate</th><th>Sets</th><th>Weight lifted</th></tr></thead>
            <tbody>
              <?php foreach (array_reverse($progressRows) as $row): ?>
                <tr>
                  <td><?= e(fmtDate($row['session_date'])) ?></td>
                  <td><?= e(fmtNum((float)$row['best_weight'])) ?> lb</td>
                  <td><?= e(fmtNum((float)$row['best_est_1rm'])) ?> lb</td>
                  <td><?= e($row['total_sets']) ?></td>
                  <td><?= e(number_format((float)$row['total_volume'], 0)) ?> lb</td>
                </tr>
              <?php endforeach; ?>
            </tbody>
          </table>
        </div>
      <?php endif; ?>
    <?php endif; ?>

    <h3>Muscles worked <span class="note"><?= $muscleDays ? 'in the last ' . e((string)$muscleDays) . ' days' : 'all time' ?></span></h3>
    <?php if (!$muscleRows): ?>
      <p class="note">No sets in this stretch of time. Muscles only show up after an exercise is linked to them.</p>
    <?php else: ?>
      <div class="table-wrap">
        <table>
          <thead><tr><th>Muscle</th><th>Area</th><th>Sets</th><th>As the main muscle</th><th>Weight lifted</th></tr></thead>
          <tbody>
            <?php foreach ($muscleRows as $row): ?>
              <tr>
                <td><?= e($row['muscle']) ?></td>
                <td><?= e($row['body_region']) ?></td>
                <td><?= e($row['total_sets']) ?></td>
                <td><?= e($row['primary_sets']) ?></td>
                <td><?= e(number_format((float)$row['primary_volume'], 0)) ?> lb</td>
              </tr>
            <?php endforeach; ?>
          </tbody>
        </table>
      </div>
    <?php endif; ?>
  <?php endif; ?>
</section>

<section id="people">
  <details class="fold">
    <summary>People</summary>
  <?php if ($users): ?>
    <ul class="plain">
      <?php foreach ($users as $user): ?>
        <li>
          <strong><?= e($user['first_name'] . ' ' . $user['last_name']) ?></strong><?php if ((int)$user['id'] === $personId): ?> <span class="note">Looking at this person.</span><?php endif; ?>
          <br>
          <span class="note">
            <?= e($user['age']) ?> years old
            · <?= e(fmtHeight((float)$user['height_inches'])) ?>
            · <?= $user['latest_weight'] !== null ? e(fmtNum((float)$user['latest_weight'])) . ' lb' : 'no weigh-in yet' ?>
            <?php if ($user['bmi'] !== null): ?> · BMI <?= e($user['bmi']) ?><?php endif; ?>
          </span>
          <br>
          <a href="mailto:<?= e($user['email']) ?>"><?= e($user['email']) ?></a>
          · <a href="tel:<?= e(preg_replace('/\D+/', '', (string)$user['phone'])) ?>"><?= e($user['phone']) ?></a>
          <br>
          <span class="note"><?= e($user['address']) ?> · training since <?= e(fmtDate($user['start_date'], false)) ?></span>
          <p class="actions">
            <a href="<?= e(pageUrl(['edit' => (int)$user['id'], 'hash' => 'people'])) ?>">Edit</a>
            <a href="<?= e(pageUrl(['person' => (int)$user['id'], 'hash' => 'weight'])) ?>">Weight and lifts</a>
            <form method="post" class="inline" data-confirm="<?= e('Remove ' . $user['first_name'] . ' and all of their workouts and weigh-ins?') ?>">
              <?= fields($csrf, ['action' => 'delete_user', 'id' => (int)$user['id'], 'return_hash' => 'people']) ?>
              <button class="text">Remove</button>
            </form>
          </p>
        </li>
      <?php endforeach; ?>
    </ul>
  <?php else: ?>
    <p>Nobody is in the log yet.</p>
  <?php endif; ?>
  </details>

  <?php
    $editingId = (string)($formUser['id'] ?? '');
    $heightVal = '';
    if ($oldAction === 'save_user') $heightVal = (string)($old['height_inches'] ?? '');
    elseif ($editUser) $heightVal = fmtNum((float)$editUser['height_inches']);
  ?>
  <details <?= $showUserForm ? 'open' : '' ?>>
    <summary><?= $editingId !== '' ? 'Update details' : 'Add someone' ?></summary>
    <form method="post" <?= $oldAction === 'save_user' ? 'data-old="1"' : '' ?>>
      <?= fields($csrf, ['action' => 'save_user', 'id' => $editingId, 'return_hash' => 'people']) ?>
      <div class="two">
        <label>First name <input name="first_name" autocomplete="given-name" required value="<?= e($formUser['first_name'] ?? '') ?>"></label>
        <label>Last name <input name="last_name" autocomplete="family-name" required value="<?= e($formUser['last_name'] ?? '') ?>"></label>
        <label>Date of birth <input name="dob" type="date" autocomplete="bday" min="1900-01-01" max="<?= e(date('Y-m-d')) ?>" required value="<?= e($formUser['dob'] ?? '') ?>"></label>
        <label>Phone <input name="phone" type="tel" autocomplete="tel" required value="<?= e($formUser['phone'] ?? '') ?>"></label>
        <label>Email <input name="email" type="email" autocomplete="email" required value="<?= e($formUser['email'] ?? '') ?>"></label>
        <label>Started training <input name="start_date" type="date" max="<?= e(date('Y-m-d')) ?>" required value="<?= e($formUser['start_date'] ?? date('Y-m-d')) ?>"></label>
        <label>Address <input name="address" autocomplete="street-address" required value="<?= e($formUser['address'] ?? '') ?>"></label>
        <label>Height (inches)
          <input name="height_inches" type="number" data-height min="1" max="119" step="0.01" required value="<?= e($heightVal) ?>">
          <span id="height-hint" class="note"></span>
        </label>
      </div>
      <p>
        <button><?= $editingId !== '' ? 'Save details' : 'Add person' ?></button>
        <?php if ($editingId !== ''): ?> <a href="<?= e(pageUrl(['hash' => 'people'])) ?>">Cancel</a><?php endif; ?>
      </p>
      <p class="note">Use inches for height, like 70 for 5'10". Ten digits is enough for the phone. It gets formatted for you.</p>
    </form>
  </details>
</section>

<section id="exercises">
  <details class="fold">
    <summary>Exercises</summary>
  <?php if ($library): ?>
    <label>Find an exercise <input type="search" id="library-filter" placeholder="Name, equipment, or muscle"></label>
    <p id="library-empty" class="note" hidden>Nothing matches.</p>
    <?php foreach ($library as $exercise):
      $primary = trim((string)($exercise['primary_muscles'] ?? ''));
      $secondary = trim((string)($exercise['secondary_muscles'] ?? ''));
      $stabilizer = trim((string)($exercise['stabilizer_muscles'] ?? ''));
      $parts = [];
      if ($primary !== '') $parts[] = 'Main: ' . $primary;
      if ($secondary !== '') $parts[] = 'Also: ' . $secondary;
      if ($stabilizer !== '') $parts[] = 'Steadying: ' . $stabilizer;
      if (!$parts) $parts[] = 'No muscles linked yet';
      $haystack = strtolower(implode(' ', [
          (string)$exercise['exercise_name'],
          (string)$exercise['equipment_type'],
          (string)$exercise['movement_type'],
          $primary, $secondary, $stabilizer,
          (string)($exercise['description'] ?? ''),
      ]));
    ?>
      <article data-name="<?= e($haystack) ?>">
        <h3><?= e($exercise['exercise_name']) ?></h3>
        <p class="note"><?= e($exercise['equipment_type']) ?> · <?= e(movementLabel((string)$exercise['movement_type'])) ?></p>
        <p><?= e(implode('. ', $parts)) ?>.</p>
        <?php if (trim((string)($exercise['description'] ?? '')) !== ''): ?><p><?= e($exercise['description']) ?></p><?php endif; ?>
      </article>
    <?php endforeach; ?>
  <?php else: ?>
    <p class="note">No exercises yet.</p>
  <?php endif; ?>
  </details>

  <?php $oldExercise = $oldAction === 'add_exercise' ? $old : []; ?>
  <details <?= $oldExercise ? 'open' : '' ?>>
    <summary>Add an exercise</summary>
  <form method="post" <?= $oldExercise ? 'data-old="1"' : '' ?>>
    <?= fields($csrf, ['action' => 'add_exercise', 'return_hash' => 'exercises']) ?>
    <div class="two">
      <label>Name <input name="exercise_name" maxlength="100" required value="<?= e($oldExercise['exercise_name'] ?? '') ?>"></label>
      <label>Equipment
        <select name="equipment_type" required>
          <?php foreach (EQUIPMENT_TYPES as $type): ?>
            <option<?= ($oldExercise['equipment_type'] ?? '') === $type ? ' selected' : '' ?>><?= e($type) ?></option>
          <?php endforeach; ?>
        </select>
      </label>
      <label>How it moves
        <select name="movement_type" required>
          <?php foreach (MOVEMENT_TYPES as $type): ?>
            <option value="<?= e($type) ?>"<?= ($oldExercise['movement_type'] ?? '') === $type ? ' selected' : '' ?>><?= e(ucfirst(movementLabel($type))) ?></option>
          <?php endforeach; ?>
        </select>
      </label>
      <label>Note <span class="note">(optional)</span> <input name="description" maxlength="255" value="<?= e($oldExercise['description'] ?? '') ?>"></label>
    </div>
    <p><button>Add exercise</button></p>
  </form>
  </details>

  <details>
    <summary>Muscles used by an exercise</summary>
    <p class="note">Primary is the main muscle, secondary helps, and stabilizer holds you steady. Saving a pair that already exists just changes its role.</p>
    <form method="post">
      <?= fields($csrf, ['return_hash' => 'exercises']) ?>
      <label>Exercise
        <select name="exercise_id" required>
          <option value="">Choose an exercise</option>
          <?php foreach ($exercises as $exercise): ?><option value="<?= e($exercise['exercise_id']) ?>"><?= e($exercise['exercise_name']) ?></option><?php endforeach; ?>
        </select>
      </label>
      <label>Muscle
        <select name="muscle_id" required>
          <option value="">Choose a muscle</option>
          <?php foreach ($muscles as $muscle): ?>
            <option value="<?= e($muscle['muscle_id']) ?>"><?= e(($muscle['common_name'] ?: $muscle['muscle_name']) . ' (' . $muscle['body_region'] . ')') ?></option>
          <?php endforeach; ?>
        </select>
      </label>
      <label>Role
        <select name="muscle_role">
          <?php foreach (MUSCLE_ROLES as $role): ?><option><?= e($role) ?></option><?php endforeach; ?>
        </select>
      </label>
      <p>
        <button name="action" value="link_muscle">Save link</button>
        <button name="action" value="unlink_muscle" class="danger">Remove link</button>
      </p>
    </form>
    <?php if ($muscles): ?>
      <div class="table-wrap">
        <table>
          <thead><tr><th>Muscle</th><th>Common name</th><th>Area</th></tr></thead>
          <tbody>
            <?php foreach ($muscles as $muscle): ?>
              <tr><td><?= e($muscle['muscle_name']) ?></td><td><?= e($muscle['common_name']) ?></td><td><?= e($muscle['body_region']) ?></td></tr>
            <?php endforeach; ?>
          </tbody>
        </table>
      </div>
    <?php endif; ?>
  </details>
</section>
<?php endif; ?>

<details open>
  <summary>About this log</summary>
  <?php
    $readmePath = __DIR__ . '/README.md';
    $readme = is_readable($readmePath) ? (string)file_get_contents($readmePath) : '';
    echo $readme !== '' ? readmeHtml($readme) : '<p>The readme file is missing.</p>';
  ?>
</details>

<script type="application/json" id="last-time-data"><?= json_encode($lastHints, JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_FORCE_OBJECT) ?></script>
<script>
(() => {
  document.addEventListener('submit', (event) => {
    const form = event.target;
    if (!(form instanceof HTMLFormElement)) return;
    if (form.dataset.confirm && !window.confirm(form.dataset.confirm)) event.preventDefault();
  });

  const whoForm = document.getElementById('who-form');
  const whoPerson = document.getElementById('who-person');
  if (whoForm && whoPerson) {
    whoForm.addEventListener('submit', () => {
      let hash = location.hash;
      if (hash === '#review' || hash === '#log') hash = '#past';
      if (['#today', '#past', '#weight', '#people', '#exercises'].includes(hash)) whoForm.action = 'index.php' + hash;
    });
    whoPerson.addEventListener('change', () => whoForm.requestSubmit());
  }

  const banner = document.querySelector('[data-banner]');
  const addButton = document.getElementById('add-set');
  if (banner && addButton && banner.dataset.banner === 'logged') addButton.focus();
  if (banner && banner.dataset.banner === 'error') {
    const oldForm = document.querySelector('[data-old]');
    const field = oldForm && oldForm.querySelector('input, select, textarea');
    if (field instanceof HTMLElement) field.focus();
  }

  const pick = document.getElementById('exercise-pick');
  const filter = document.getElementById('exercise-filter');
  const hint = document.getElementById('last-time');
  const weightLabel = document.getElementById('weight-label-text');
  const bodyNote = document.getElementById('bodyweight-note');
  let hints = {};
  try { hints = JSON.parse(document.getElementById('last-time-data').textContent || '{}'); } catch (_) { hints = {}; }
  const showHint = () => {
    if (pick && weightLabel && bodyNote) {
      const option = pick.options[pick.selectedIndex];
      const isBody = !!(option && option.dataset.equipment === 'Bodyweight');
      weightLabel.textContent = isBody ? 'Added weight (lb)' : 'Weight (lb)';
      const body = bodyNote.dataset.body || '';
      if (!isBody) bodyNote.textContent = '';
      else if (body !== '' && Number(body) > 0) bodyNote.textContent = 'This saves ' + body + ' lb from the latest weigh-in, plus whatever you add.';
      else bodyNote.textContent = 'No weigh-in on file, so only the added weight is saved.';
    }
    if (!pick || !hint) return;
    if (!pick.value) { hint.textContent = ''; return; }
    hint.textContent = hints[pick.value] || 'First time logging this one.';
  };
  if (pick) pick.addEventListener('change', showHint);
  showHint();
  if (filter && pick) {
    const saved = [...pick.options].map((option) => ({ value: option.value, text: option.text, equipment: option.dataset.equipment || '' }));
    filter.addEventListener('keydown', (event) => {
      if (event.key === 'Enter') event.preventDefault();
    });
    filter.addEventListener('input', () => {
      const query = filter.value.trim().toLowerCase();
      const current = pick.value;
      pick.replaceChildren();
      saved.forEach((option) => {
        if (option.value !== '' && query && !option.text.toLowerCase().includes(query)) return;
        const next = new Option(option.text, option.value, false, option.value === current);
        if (option.equipment) next.dataset.equipment = option.equipment;
        pick.add(next);
      });
      showHint();
    });
  }

  const libraryFilter = document.getElementById('library-filter');
  const libraryEmpty = document.getElementById('library-empty');
  if (libraryFilter) {
    libraryFilter.addEventListener('input', () => {
      const query = libraryFilter.value.trim().toLowerCase();
      let shown = 0;
      document.querySelectorAll('[data-name]').forEach((item) => {
        const match = query === '' || (item.dataset.name || '').includes(query);
        item.hidden = !match;
        if (match) shown += 1;
      });
      if (libraryEmpty) libraryEmpty.hidden = shown !== 0;
    });
  }

  const inches = document.querySelector('[data-height]');
  const heightHint = document.getElementById('height-hint');
  const showHeight = () => {
    if (!inches || !heightHint) return;
    const total = Math.round(Number(inches.value));
    heightHint.textContent = total > 0 ? "That's " + Math.floor(total / 12) + "'" + (total % 12) + '"' : '';
  };
  if (inches) {
    inches.addEventListener('input', showHeight);
    showHeight();
  }

  document.querySelectorAll('.running').forEach((el) => {
    const paint = () => {
      const start = new Date(el.dataset.start || '').getTime();
      if (!start) return;
      const minutes = Math.max(0, Math.floor((Date.now() - start) / 60000));
      if (minutes < 1) el.textContent = 'under a minute';
      else if (minutes < 60) el.textContent = minutes + ' min';
      else {
        const hours = Math.floor(minutes / 60);
        const rest = minutes % 60;
        el.textContent = rest ? hours + ' hr ' + rest + ' min' : (hours === 1 ? '1 hour' : hours + ' hours');
      }
    };
    paint();
    setInterval(paint, 30000);
  });

  const restKey = 'workoutRestEnds';
  const restOut = document.getElementById('rest-left');
  let restTimer = null;
  const paintRest = () => {
    if (!restOut) return;
    const ends = Number(sessionStorage.getItem(restKey) || 0);
    if (!ends) { restOut.textContent = ''; return; }
    const left = Math.round((ends - Date.now()) / 1000);
    if (left <= 0) {
      restOut.textContent = 'Time for the next set.';
      sessionStorage.removeItem(restKey);
      if (restTimer) clearInterval(restTimer);
      restTimer = null;
      return;
    }
    const minutes = Math.floor(left / 60);
    const seconds = String(left % 60).padStart(2, '0');
    restOut.textContent = minutes + ':' + seconds + ' left';
  };
  document.querySelectorAll('[data-rest]').forEach((button) => {
    button.addEventListener('click', () => {
      sessionStorage.setItem(restKey, String(Date.now() + Number(button.dataset.rest) * 1000));
      if (restTimer) clearInterval(restTimer);
      paintRest();
      restTimer = setInterval(paintRest, 250);
    });
  });
  const restStop = document.getElementById('rest-stop');
  if (restStop) {
    restStop.addEventListener('click', () => {
      sessionStorage.removeItem(restKey);
      if (restTimer) clearInterval(restTimer);
      restTimer = null;
      if (restOut) restOut.textContent = '';
    });
  }
  if (Number(sessionStorage.getItem(restKey) || 0) > Date.now()) {
    paintRest();
    restTimer = setInterval(paintRest, 250);
  }
})();
</script>
</body>
</html>
