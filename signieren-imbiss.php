<?php
// Signiert mumble-imbiss-theme.zip für das automatische Update. Aufruf: php signieren-imbiss.php <version> [schluesseldatei]
// Der geheime Schlüssel liegt NICHT im Speicher (Standard: /home/claude/.erika-signatur/mumblegastro-update.key).
if ( PHP_SAPI !== 'cli' ) { exit( 1 ); }
$ver = $argv[1] ?? '';
if ( ! preg_match( '/^[0-9.]+$/', $ver ) ) { fwrite( STDERR, "Version fehlt\n" ); exit( 1 ); }
$kf  = $argv[2] ?? '/home/claude/.erika-signatur/mumblegastro-update.key';
$sk  = base64_decode( trim( (string) @file_get_contents( $kf ) ), true );
if ( false === $sk || SODIUM_CRYPTO_SIGN_SECRETKEYBYTES !== strlen( $sk ) ) { fwrite( STDERR, "Schlüssel fehlt\n" ); exit( 1 ); }
$zip = __DIR__ . '/mumble-imbiss-theme.zip';
$z   = new ZipArchive();
if ( true !== $z->open( $zip ) || ! preg_match( '/^\s*Version:\s*([0-9.]+)/mi', (string) $z->getFromName( 'mumble/style.css' ), $m ) || $m[1] !== $ver ) { fwrite( STDERR, "ZIP-Version passt nicht\n" ); exit( 1 ); }
$z->close();
$sha = hash_file( 'sha256', $zip );
$sig = sodium_crypto_sign_detached( "mumble-imbiss-theme\n" . $ver . "\n" . $sha, $sk );
if ( ! sodium_crypto_sign_verify_detached( $sig, "mumble-imbiss-theme\n" . $ver . "\n" . $sha, sodium_crypto_sign_publickey_from_secretkey( $sk ) ) ) { exit( 1 ); }
file_put_contents( __DIR__ . '/mumble-imbiss-version.json', json_encode( array( 'version' => $ver, 'datum' => date( 'Y-m-d' ), 'sha256' => $sha, 'sig' => base64_encode( $sig ) ), JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES ) . "\n" );
echo "signiert $ver $sha\n";
