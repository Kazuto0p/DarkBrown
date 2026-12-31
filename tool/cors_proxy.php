<?php
/**
 * Local CORS proxy for Flutter web.
 *
 * The live Naturelite API does not send Access-Control-Allow-Origin,
 * so Chrome blocks calls from http://localhost. Point the app at this
 * proxy while you run the web build:
 *
 *   php -S 127.0.0.1:8090 tool/cors_proxy.php
 *   flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8090
 *
 * Change $target when the backend host changes.
 */
$target = rtrim(getenv('API_TARGET') ?: 'https://darkbrown.astack.co/backend/public', '/');

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Authorization, Content-Type, Accept, X-Requested-With');

if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$uri = $_SERVER['REQUEST_URI'] ?? '/';
$path = parse_url($uri, PHP_URL_PATH) ?: '/';
$query = parse_url($uri, PHP_URL_QUERY);
$url = $target . $path . ($query ? ('?' . $query) : '');

$contentType = $_SERVER['CONTENT_TYPE'] ?? $_SERVER['HTTP_CONTENT_TYPE'] ?? '';
$isMultipart = stripos($contentType, 'multipart/form-data') !== false;

$headers = [];
foreach (getallheaders() ?: [] as $name => $value) {
    $lower = strtolower($name);
    if (in_array($lower, ['host', 'origin', 'referer', 'content-length', 'accept-encoding'], true)) {
        continue;
    }
    // Rebuilt multipart bodies get a new boundary from curl, so the original
    // Content-Type must not be forwarded or the API will ignore every field.
    if ($isMultipart && $lower === 'content-type') {
        continue;
    }
    $headers[] = $name . ': ' . $value;
}

$ch = curl_init($url);
curl_setopt($ch, CURLOPT_CUSTOMREQUEST, $_SERVER['REQUEST_METHOD'] ?? 'GET');
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_HEADER, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
curl_setopt($ch, CURLOPT_FOLLOWLOCATION, false);
curl_setopt($ch, CURLOPT_ENCODING, '');

if ($isMultipart) {
    $post = $_POST;
    foreach ($_FILES as $key => $file) {
        if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
            continue;
        }
        $post[$key] = new CURLFile($file['tmp_name'], $file['type'] ?: 'application/octet-stream', $file['name']);
    }
    curl_setopt($ch, CURLOPT_POSTFIELDS, $post);
} elseif (($_SERVER['REQUEST_METHOD'] ?? '') === 'POST') {
    curl_setopt($ch, CURLOPT_POSTFIELDS, file_get_contents('php://input'));
}

$raw = curl_exec($ch);
if ($raw === false) {
    http_response_code(502);
    header('Content-Type: application/json');
    echo json_encode(['status' => '0', 'msg' => 'Proxy could not reach the API']);
    exit;
}

$status = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$headerSize = curl_getinfo($ch, CURLINFO_HEADER_SIZE);
curl_close($ch);

$responseHeaders = substr($raw, 0, $headerSize);
$body = substr($raw, $headerSize);
http_response_code($status ?: 502);

foreach (explode("\r\n", $responseHeaders) as $line) {
    if (stripos($line, 'Content-Type:') === 0) {
        header($line);
    }
}

echo $body;
