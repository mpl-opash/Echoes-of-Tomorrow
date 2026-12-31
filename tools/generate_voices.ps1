$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Speech
$rootDir = Split-Path -Parent $PSScriptRoot
$assetsDir = Join-Path $rootDir "assets"
$outDir = Join-Path $assetsDir "voices"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$male = "Microsoft David Desktop"
$female = "Microsoft Zira Desktop"

$clips = @(
    @{ file = "open_record.wav"; voice = $male; rate = 0; text = "Record recovered. AION authorized your disappearance." },
    @{ file = "open_choice.wav"; voice = $female; rate = 0; text = "Choose the community garage or corporate redevelopment. Press T to compare outcomes." },
    @{ file = "open_future.wav"; voice = $female; rate = -1; text = "2065. Your decision changed this district. Press Y to toggle the future view." },
    @{ file = "op_roll.wav"; voice = $female; rate = -1; text = "Maya's name is on the wall. She died twenty years after the city deleted her." },
    @{ file = "op_ledger.wav"; voice = $male; rate = 0; text = "A nurse signed every missing birth certificate. Her testimony is still on tape." },
    @{ file = "op_battery.wav"; voice = $male; rate = 1; text = "Arjun radios in. Keep the cells in your car until you reach the garage road." },
    @{ file = "op_shipment.wav"; voice = $male; rate = 0; text = "The crates bear your old employee number. AION has been paying for the workshop." },
    @{ file = "op_voice.wav"; voice = $female; rate = -1; text = "A voice on the tape says, Erase the operator first. It sounds like you." },
    @{ file = "op_signature.wav"; voice = $female; rate = -1; text = "Match confirmed. Alex Vale designed the memory purge and volunteered for its first trial." },
    @{ file = "op_clinic.wav"; voice = $male; rate = -1; text = "The backup generator ran for eleven minutes. AION diverted its last charge." },
    @{ file = "op_relay.wav"; voice = $male; rate = 0; text = "The ward lights return. One remaining feed can power the neighborhood or the AION vault." },
    @{ file = "op_key_west.wav"; voice = $female; rate = 0; text = "West key accepted. Drive the receiver along the south road to complete the link." },
    @{ file = "op_key_east.wav"; voice = $female; rate = -1; text = "The reply arrives twenty years early. ORIGIN has handed you its only administrator key." },
    @{ file = "op_letter.wav"; voice = $female; rate = -1; text = "Maya writes a single question. Who gets to correct the record when we are gone?" },
    @{ file = "op_reply.wav"; voice = $male; rate = -1; text = "Your successor has left the envelope open. Inside is a blank page and your garage key." },
    @{ file = "op_monument.wav"; voice = $female; rate = -1; text = "In 2065 the monument hums with names saved across both timelines." },
    @{ file = "op_beacon.wav"; voice = $male; rate = 0; text = "The dawn beacon locks onto Nova Meridian. One final choice decides who remembers." },
    @{ file = "chapter6.wav"; voice = $female; rate = -1; text = "The Echo After. Twenty years of choices converge at the dawn beacon. Preserve living memory for the next generation, or seal the ledger forever." },
    @{ file = "legacy_new_civ.wav"; voice = $female; rate = -1; text = "The New Civilization. Nova Meridian writes its charter in the open. Every resident carries a shared copy of tomorrow." },
    @{ file = "legacy_collapse.wav"; voice = $male; rate = -1; text = "The Collapse. When the vault failed, the city fell silent. Only small crews kept the lights alive block by block." },
    @{ file = "legacy_forgotten.wav"; voice = $male; rate = -1; text = "The Forgotten. You sealed every record, including your own. The city wakes to peace without knowing who paid for it." },
    @{ file = "legacy_new_civ_0.wav"; voice = $female; rate = 0; text = "A regional relay dropped offline in 2065. The north park terminal holds the schematic." },
    @{ file = "legacy_new_civ_1.wav"; voice = $female; rate = 0; text = "Neighborhood engineers restore the relay mesh. Workshop deliveries earn ten extra dollars." },
    @{ file = "legacy_collapse_0.wav"; voice = $male; rate = 0; text = "The depot signal tower lost sync. The market retains a manual timing crystal." },
    @{ file = "legacy_collapse_1.wav"; voice = $male; rate = 0; text = "Crews relight the corridor. District shifts generate an extra ten dollars in trade." },
    @{ file = "legacy_forgotten_0.wav"; voice = $female; rate = 0; text = "One unsigned notebook survived at the cafe. The archive still has the vault key." },
    @{ file = "legacy_forgotten_1.wav"; voice = $female; rate = 0; text = "The notebook is returned quietly. The clinic now treats you free of charge." },
    @{ file = "venue_clinic.wav"; voice = $female; rate = 0; text = "Meridian Clinic. Treatment complete." },
    @{ file = "venue_archive.wav"; voice = $male; rate = -1; text = "Archive. AION introduced ORIGIN in 2042. Public records vanished shortly afterward." },
    @{ file = "venue_cafe.wav"; voice = $female; rate = 0; text = "Welcome to the Community Cafe." },
    @{ file = "job_manifest_start.wav"; voice = $female; rate = 0; text = "The missing manifest. Change year to 2065 and scan at city centre." },
    @{ file = "job_manifest_scan.wav"; voice = $female; rate = 0; text = "Maya found the missing names. Switch back to 2045 and deliver in the east." },
    @{ file = "job_complete.wav"; voice = $male; rate = 0; text = "Job completed. Trust increased." },
    @{ file = "police_cleared.wav"; voice = $male; rate = 0; text = "Dispatch confirmed the erasure order. You have twenty-five seconds to cross." }
)

function Get-WavEnvelope([string]$path) {
    $bytes = [System.IO.File]::ReadAllBytes($path)
    $channels = [BitConverter]::ToInt16($bytes, 22)
    $sampleRate = [BitConverter]::ToInt32($bytes, 24)
    $bitsPerSample = [BitConverter]::ToInt16($bytes, 34)
    $pos = 12
    $dataStart = 44
    $dataLen = $bytes.Length - 44
    while ($pos + 8 -lt $bytes.Length) {
        $id = [System.Text.Encoding]::ASCII.GetString($bytes, $pos, 4)
        $len = [BitConverter]::ToInt32($bytes, $pos + 4)
        if ($id -eq "data") {
            $dataStart = $pos + 8
            $dataLen = [Math]::Min($len, $bytes.Length - $dataStart)
            break
        }
        $pos += 8 + $len
    }
    $bytesPerFrame = $channels * ($bitsPerSample / 8)
    $totalFrames = [Math]::Floor($dataLen / $bytesPerFrame)
    $win = [Math]::Max(1, [Math]::Floor($sampleRate / 24))
    $raw = New-Object System.Collections.Generic.List[double]
    $peak = 0.0001
    for ($f = 0; $f -lt $totalFrames; $f += $win) {
        $end = [Math]::Min($totalFrames, $f + $win)
        $sum = 0.0
        $cnt = 0
        for ($i = $f; $i -lt $end; $i += 4) {
            $s = [BitConverter]::ToInt16($bytes, $dataStart + $i * $bytesPerFrame) / 32768.0
            $sum += $s * $s
            $cnt++
        }
        $rms = [Math]::Sqrt($sum / [Math]::Max(1, $cnt))
        $raw.Add($rms)
        if ($rms -gt $peak) { $peak = $rms }
    }
    $norm = @()
    foreach ($v in $raw) {
        $norm += [Math]::Round($v / $peak, 2)
    }
    return $norm
}

$fmt = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(16000, [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen, [System.Speech.AudioFormat.AudioChannel]::Mono)
$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
$envelopes = [ordered]@{}
$envelopes["res://assets/arjun.wav"] = Get-WavEnvelope (Join-Path $assetsDir "arjun.wav")
$envelopes["res://assets/maya.wav"] = Get-WavEnvelope (Join-Path $assetsDir "maya.wav")

foreach ($clip in $clips) {
    $dest = Join-Path $outDir $clip.file
    $synth.SelectVoice($clip.voice)
    $synth.Rate = $clip.rate
    $synth.Volume = 92
    $synth.SetOutputToWaveFile($dest, $fmt)
    $synth.Speak($clip.text)
    $synth.SetOutputToNull()
    $envelopes["res://assets/voices/$($clip.file)"] = Get-WavEnvelope $dest
}
$synth.Dispose()

$jsonEntries = @()
foreach ($k in $envelopes.Keys) {
    $arrStr = ($envelopes[$k] | ForEach-Object { $_.ToString([System.Globalization.CultureInfo]::InvariantCulture) }) -join ", "
    $jsonEntries += ('"' + $k + '": [' + $arrStr + ']')
}
$gd = "extends RefCounted`nconst ENVELOPE = {`n" + ($jsonEntries -join ",`n") + "`n}`n"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText((Join-Path (Join-Path $rootDir "game") "voice_curve.gd"), $gd, $utf8NoBom)
$totalKB = [math]::Round(((Get-ChildItem -LiteralPath $outDir -Filter *.wav | Measure-Object Length -Sum).Sum / 1KB), 1)
Write-Host "Generated $($clips.Count) WAV clips ($totalKB KB total) and updated voice_curve.gd"
