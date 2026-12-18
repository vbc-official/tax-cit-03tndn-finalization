import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
