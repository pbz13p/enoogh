const vals = (o) => Object.values(o || {});
export const title = "Enoogh 一期承诺：打卡、报备、申诉和扣钱";
export const state = (v) => {
  if (v.finished) return "结营";
  const today = v.day <= Object.keys(v.st).length ? v.st[v.day] : "todo";
  const t = { todo: "今天还没打卡", done: "今天已打卡", excused: "今天已报备" }[today];
  const L = vals(v.led);
  const m = L.includes("charged") ? "扣过钱" : L.includes("pending") ? "有待扣" : "没欠钱";
  return `${t}，${m}`;
};
export const group = (v) => (v.finished ? "结营" : vals(v.led).includes("charged") ? "扣过钱" : vals(v.led).includes("pending") ? "有待扣" : "没欠钱");
export const colors = { "没欠钱": "teal", "有待扣": "orange", "扣过钱": "pink", "结营": "blue" };
export const step = (action, from, to) => ({
  YouCheckIn: "你打卡",
  YouCheckInLate: "你补昨天的卡（中午前）",
  YouUndo: "你撤回今天的打卡",
  YouExcuseToday: "你报备今天生病或有急事",
  YouAppeal: "你申诉一笔待扣",
  NoonPasses: "过了中午",
  MidnightPasses: "过了午夜，到新的一天",
  FinalSettle: "一期结束，结营",
  SundayCharge: "周日合并扣款",
  Done: null,
}[action] ?? action);
