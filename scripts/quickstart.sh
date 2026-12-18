#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="035"
SKILL_SLUG="tax-cit-03tndn-finalization"
REPO_URL="https://github.com/vbc-official/tax-cit-03tndn-finalization.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "BCTC năm đã hoàn thiện" "Bảng Cân đối kế toán, Báo cáo Kết quả hoạt động kinh doanh (Lợi nhuận kế toán trước thuế -> Chỉ tiêu A1)."
  printf '  - %s: %s\n' "Tổng doanh thu năm xác định thuế suất" "Tổng doanh thu của năm trước liền kề (hoặc năm hiện hành theo quy định Luật 67/2025) để xét ngưỡng 3 tỷ và 50 tỷ."
  printf '  - %s: %s\n' "Bảng kê điều chỉnh B2 - B11" "Chi phí không được trừ B4, chênh lệch tỷ giá đánh giá lại, doanh thu tính thuế khác."
  printf '  - %s: %s\n' "Thông tin ưu đãi & chuyển lỗ" "Hồ sơ miễn giảm theo NQ 198/2025 (nếu có), bảng theo dõi lỗ 5 năm và chứng từ đã tạm nộp."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Tờ khai quyết toán 03/TNDN và đầy đủ các phụ lục (03-1A, 03-2, 03-3A, GDLK nếu có)."
  printf '%s\n' "2. [ ] Bảng thuyết minh căn cứ xác định thuế suất 15%, 17% hay 20%."
  printf '%s\n' "3. [ ] Bảng giải trình chi tiết các khoản điều chỉnh tăng/giảm từ A1 sang B12."
  printf '%s\n' "4. [ ] Bút toán hạch toán thuế TNDN hiện hành bổ sung (TK 8211 / TK 3334) sau quyết toán."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
