# Fix duplicate null checks in dm_detail_page.dart
$filePath = "lib\Screens\dm_detail_page.dart"
$content = Get-Content $filePath -Raw

# Fix first duplicate (around line 142)
$content = $content -replace "(\s+final data = doc\.data\(\);`r?`n\s+if \(data == null\) continue;)`r?`n\s+if \(data == null\) continue;", '$1'

# Fix second duplicate (around line 472)
$content = $content -replace "(\s+final d = doc\.data\(\);`r?`n\s+if \(d == null\) return const SizedBox\.shrink\(\);)`r?`n\s+if \(d == null\) return const SizedBox\.shrink\(\);", '$1'

Set-Content -Path $filePath -Value $content -NoNewline

Write-Host "Fixed duplicate null checks"
