# Script to update admin colors from purple to green

$greenColor = "const Color.fromARGB(255, 130, 160, 130)"
$files = Get-ChildItem -Path "lib/features/admin" -Filter "*.dart" -Recurse

$totalFiles = 0
$updatedFiles = 0

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    $originalContent = $content
    
    # Replace Colors.deepPurple
    $content = $content -replace "Colors\.deepPurple", $greenColor
    
    # Replace Colors.purple (but not purpleAccent)
    $content = $content -replace "Colors\.purple(?!Accent)", $greenColor
    
    # Replace Colors.purpleAccent
    $content = $content -replace "Colors\.purpleAccent", "const Color(0xFF4CAF50)"
    
    $totalFiles++
    
    if ($content -ne $originalContent) {
        Set-Content -Path $file.FullName -Value $content -NoNewline
        Write-Output "Updated: $($file.Name)"
        $updatedFiles++
    }
}

Write-Output "`nTotal files processed: $totalFiles"
Write-Output "Files updated: $updatedFiles"
