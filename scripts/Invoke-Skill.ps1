<#
.SYNOPSIS
PowerShell runner for standalone skill repository tax-cit-03tndn-finalization.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/tax-cit-03tndn-finalization'
)

$ErrorActionPreference = 'Stop'
$SkillId = '035'
$SkillSlug = 'tax-cit-03tndn-finalization'
$RepoUrl = 'https://github.com/vbc-official/tax-cit-03tndn-finalization.git'

$RequiredInputs = @(
    @{ Field = 'BCTC năm đã hoàn thiện'; Detail = 'Bảng Cân đối kế toán, Báo cáo Kết quả hoạt động kinh doanh (Lợi nhuận kế toán trước thuế -> Chỉ tiêu A1).' },
    @{ Field = 'Tổng doanh thu năm xác định thuế suất'; Detail = 'Tổng doanh thu của năm trước liền kề (hoặc năm hiện hành theo quy định Luật 67/2025) để xét ngưỡng 3 tỷ và 50 tỷ.' },
    @{ Field = 'Bảng kê điều chỉnh B2 - B11'; Detail = 'Chi phí không được trừ B4, chênh lệch tỷ giá đánh giá lại, doanh thu tính thuế khác.' },
    @{ Field = 'Thông tin ưu đãi & chuyển lỗ'; Detail = 'Hồ sơ miễn giảm theo NQ 198/2025 (nếu có), bảng theo dõi lỗ 5 năm và chứng từ đã tạm nộp.' }
)
$Checklist = @(
    'Tờ khai quyết toán 03/TNDN và đầy đủ các phụ lục (03-1A, 03-2, 03-3A, GDLK nếu có).',
    'Bảng thuyết minh căn cứ xác định thuế suất 15%, 17% hay 20%.',
    'Bảng giải trình chi tiết các khoản điều chỉnh tăng/giảm từ A1 sang B12.',
    'Bút toán hạch toán thuế TNDN hiện hành bổ sung (TK 8211 / TK 3334) sau quyết toán.'
)

$WorkflowSteps = @(
    @{ Step = 'Xác định thuế suất TNDN áp dụng theo Luật 67/2025/QH15'; Actions = @('Kiểm tra điều kiện doanh thu và mối quan hệ liên kết (lưu ý DN có quan hệ liên kết với DN lớn không thuộc diện áp dụng 15%/17% theo quy định chống chia tách).', 'Xác định mức thuế suất: 15% (doanh thu năm <= 3 tỷ đồng), 17% (doanh thu năm > 3 tỷ đến <= 50 tỷ đồng), hoặc 20% (trường hợp còn lại).') },
    @{ Step = 'Lập Phụ lục 03-1A/TNDN và kết chuyển Chỉ tiêu A1'; Actions = @('Nhập số liệu doanh thu, giá vốn, chi phí tài chính, bán hàng, quản lý từ Báo cáo KQKD vào Phụ lục 03-1A/TNDN.', 'Đảm bảo Tổng lợi nhuận kế toán trước thuế trên 03-1A/TNDN khớp tuyệt đối với Chỉ tiêu A1 trên Tờ khai 03/TNDN.') },
    @{ Step = 'Thực hiện điều chỉnh từ Lợi nhuận kế toán sang Thu nhập chịu thuế (B1 - B14)'; Actions = @('Điền đầy đủ các khoản điều chỉnh tăng (B2 - B7, trọng tâm B4 chi phí không được trừ) và điều chỉnh giảm (B9 - B11, như hoàn nhập dự phòng đã loại năm trước, lãi chênh lệch tỷ giá chưa thực hiện của tiền/phải thu).', 'Kiểm tra Thu nhập chịu thuế B12 = A1 + B1 - B8; tách riêng thu nhập từ chuyển nhượng BĐS nếu có.') },
    @{ Step = 'Kết chuyển lỗ, tính thuế và áp dụng ưu đãi miễn giảm'; Actions = @('Lập Phụ lục 03-2/TNDN để chuyển lỗ các năm trước vào Chỉ tiêu C3a (tối đa không quá thu nhập dương C2).', 'Tính thuế TNDN phát sinh theo thuế suất 15%/17%/20%, trừ số thuế được miễn giảm (ví dụ miễn 3 năm theo NQ 198/2025 trên Phụ lục 03-3A) để ra Chỉ tiêu D1.') },
    @{ Step = 'Đối chiếu số đã tạm nộp và hoàn thiện hồ sơ quyết toán'; Actions = @('Điền số thuế TNDN đã tạm nộp trong năm (và nộp thừa năm trước chuyển sang) vào Chỉ tiêu E1 để xác định số còn phải nộp (G1) hoặc nộp thừa.', 'Kiểm tra ngưỡng 80% tạm nộp và xuất bộ tờ khai XML nộp kèm BCTC qua eTax.') }
)
$Rules = @(
    'Thu nhập chịu thuế (B12) = Lợi nhuận kế toán trước thuế (A1) + Điều chỉnh tăng (B1) - Điều chỉnh giảm (B8).',
    'Thu nhập tính thuế (C4) = Thu nhập chịu thuế (C1) - Thu nhập miễn thuế (C2) - Lỗ kết chuyển (C3).',
    'Thuế suất TNDN (Luật 67/2025): 15% (DT <= 3 tỷ); 17% (3 tỷ < DT <= 50 tỷ); 20% (DT > 50 tỷ hoặc có quan hệ liên kết không đủ điều kiện).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Lập Quyết toán Thuế TNDN 03/TNDN (thuế suất 15/17/20% Luật 67/2025)'
            Category = 'Thuế & Kế toán Doanh nghiệp 2026'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
