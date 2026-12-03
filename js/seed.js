// Example data for demo mode only (before Supabase is connected). Dates are relative to today.
const day = (n) => { const d = new Date(); d.setDate(d.getDate() + n); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`; };

export const SEED_TASKS = [
  { title: "Lab report: enzymes", course: "Biology", kind: "deadline", due_date: day(2), due_time: "23:59", status: "working" },
  { title: "Essay: causes of WW1", course: "History", kind: "deadline", due_date: day(5), status: "todo" },
  { title: "Group project: to-do app", course: "Programming", kind: "deadline", due_date: day(9), status: "todo" },
  { title: "Statistics test", course: "Math", kind: "exam", due_date: day(12), due_time: "09:00", status: "todo" },
  { title: "Exercise sheet 4", course: "Math", kind: "deadline", due_date: day(-1), status: "todo" },
  { title: "Read chapter 3", course: "History", kind: "todo", due_date: day(0), status: "todo" },
  { title: "Print lecture slides", course: null, kind: "todo", due_date: day(1), status: "todo" },
  { title: "Email teacher about project groups", course: "Programming", kind: "todo", due_date: day(3), status: "todo" },
  { title: "Quiz 1", course: "Biology", kind: "deadline", due_date: day(-6), status: "done", completed_at: new Date().toISOString() },
];

export const SEED_COURSES = [
  { name: "Math", color: "#3B9BFF", canvas_url: null, site_url: null, sort: 0 },
  { name: "Biology", color: "#2EC4B6", canvas_url: null, site_url: null, sort: 1 },
  { name: "History", color: "#F6AD55", canvas_url: null, site_url: null, sort: 2 },
  { name: "Programming", color: "#9F7AEA", canvas_url: null, site_url: null, sort: 3 },
];
