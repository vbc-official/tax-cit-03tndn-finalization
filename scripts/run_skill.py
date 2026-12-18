#!/usr/bin/env python3
"""Python runner and input validator for tax-cit-03tndn-finalization."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "035",
  "slug": "tax-cit-03tndn-finalization",
  "title": "Lập Quyết toán Thuế TNDN 03/TNDN (thuế suất 15/17/20% Luật 67/2025)",
  "description": "Hướng dẫn lập hoàn chỉnh Tờ khai quyết toán Thuế TNDN Mẫu 03/TNDN và các phụ lục đi kèm theo Luật Thuế TNDN số 67/2025/QH15, xác định đúng bậc thuế suất 15%, 17% hay 20% theo ngưỡng doanh thu.",
  "category": "Thuế & Kế toán Doanh nghiệp 2026",
  "language": "vi",
  "nd30Compliant": true,
  "inputsRequired": [
    {
      "field": "BCTC năm đã hoàn thiện",
      "detail": "Bảng Cân đối kế toán, Báo cáo Kết quả hoạt động kinh doanh (Lợi nhuận kế toán trước thuế -> Chỉ tiêu A1)."
    },
    {
      "field": "Tổng doanh thu năm xác định thuế suất",
      "detail": "Tổng doanh thu của năm trước liền kề (hoặc năm hiện hành theo quy định Luật 67/2025) để xét ngưỡng 3 tỷ và 50 tỷ."
    },
    {
      "field": "Bảng kê điều chỉnh B2 - B11",
      "detail": "Chi phí không được trừ B4, chênh lệch tỷ giá đánh giá lại, doanh thu tính thuế khác."
    },
    {
      "field": "Thông tin ưu đãi & chuyển lỗ",
      "detail": "Hồ sơ miễn giảm theo NQ 198/2025 (nếu có), bảng theo dõi lỗ 5 năm và chứng từ đã tạm nộp."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Xác định thuế suất TNDN áp dụng theo Luật 67/2025/QH15",
      "actions": [
        "Kiểm tra điều kiện doanh thu và mối quan hệ liên kết (lưu ý DN có quan hệ liên kết với DN lớn không thuộc diện áp dụng 15%/17% theo quy định chống chia tách).",
        "Xác định mức thuế suất: 15% (doanh thu năm <= 3 tỷ đồng), 17% (doanh thu năm > 3 tỷ đến <= 50 tỷ đồng), hoặc 20% (trường hợp còn lại)."
      ]
    },
    {
      "stepTitle": "Lập Phụ lục 03-1A/TNDN và kết chuyển Chỉ tiêu A1",
      "actions": [
        "Nhập số liệu doanh thu, giá vốn, chi phí tài chính, bán hàng, quản lý từ Báo cáo KQKD vào Phụ lục 03-1A/TNDN.",
        "Đảm bảo Tổng lợi nhuận kế toán trước thuế trên 03-1A/TNDN khớp tuyệt đối với Chỉ tiêu A1 trên Tờ khai 03/TNDN."
      ]
    },
    {
      "stepTitle": "Thực hiện điều chỉnh từ Lợi nhuận kế toán sang Thu nhập chịu thuế (B1 - B14)",
      "actions": [
        "Điền đầy đủ các khoản điều chỉnh tăng (B2 - B7, trọng tâm B4 chi phí không được trừ) và điều chỉnh giảm (B9 - B11, như hoàn nhập dự phòng đã loại năm trước, lãi chênh lệch tỷ giá chưa thực hiện của tiền/phải thu).",
        "Kiểm tra Thu nhập chịu thuế B12 = A1 + B1 - B8; tách riêng thu nhập từ chuyển nhượng BĐS nếu có."
      ]
    },
    {
      "stepTitle": "Kết chuyển lỗ, tính thuế và áp dụng ưu đãi miễn giảm",
      "actions": [
        "Lập Phụ lục 03-2/TNDN để chuyển lỗ các năm trước vào Chỉ tiêu C3a (tối đa không quá thu nhập dương C2).",
        "Tính thuế TNDN phát sinh theo thuế suất 15%/17%/20%, trừ số thuế được miễn giảm (ví dụ miễn 3 năm theo NQ 198/2025 trên Phụ lục 03-3A) để ra Chỉ tiêu D1."
      ]
    },
    {
      "stepTitle": "Đối chiếu số đã tạm nộp và hoàn thiện hồ sơ quyết toán",
      "actions": [
        "Điền số thuế TNDN đã tạm nộp trong năm (và nộp thừa năm trước chuyển sang) vào Chỉ tiêu E1 để xác định số còn phải nộp (G1) hoặc nộp thừa.",
        "Kiểm tra ngưỡng 80% tạm nộp và xuất bộ tờ khai XML nộp kèm BCTC qua eTax."
      ]
    }
  ],
  "rules": [
    "Thu nhập chịu thuế (B12) = Lợi nhuận kế toán trước thuế (A1) + Điều chỉnh tăng (B1) - Điều chỉnh giảm (B8).",
    "Thu nhập tính thuế (C4) = Thu nhập chịu thuế (C1) - Thu nhập miễn thuế (C2) - Lỗ kết chuyển (C3).",
    "Thuế suất TNDN (Luật 67/2025): 15% (DT <= 3 tỷ); 17% (3 tỷ < DT <= 50 tỷ); 20% (DT > 50 tỷ hoặc có quan hệ liên kết không đủ điều kiện)."
  ],
  "pitfalls": [
    "Tự động áp dụng thuế suất 15% hoặc 17% dù doanh nghiệp có quan hệ liên kết với doanh nghiệp không đáp ứng điều kiện doanh thu theo Luật 67/2025/QH15.",
    "Quên loại trừ chênh lệch tỷ giá đánh giá lại cuối năm của khoản mục tiền và nợ phải thu tại chỉ tiêu điều chỉnh giảm hoặc điều chỉnh tăng.",
    "Không đối chiếu khớp giữa chỉ tiêu E1 (thuế đã tạm nộp) trên 03/TNDN với số thực nộp trên sổ cái TK 3334 và cổng eTax."
  ],
  "checklist": [
    "Tờ khai quyết toán 03/TNDN và đầy đủ các phụ lục (03-1A, 03-2, 03-3A, GDLK nếu có).",
    "Bảng thuyết minh căn cứ xác định thuế suất 15%, 17% hay 20%.",
    "Bảng giải trình chi tiết các khoản điều chỉnh tăng/giảm từ A1 sang B12.",
    "Bút toán hạch toán thuế TNDN hiện hành bổ sung (TK 8211 / TK 3334) sau quyết toán."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
