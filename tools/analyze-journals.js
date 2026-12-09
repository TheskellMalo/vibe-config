// analyze-journals.js — analyse les conversations Vibe (journals JSONL) pour trouver
// les gaspillages de tokens : conso par session, outils utilises, appels dupliques,
// grosses sorties, commandes en echec, fichiers relus.
//
// Usage :  node analyze-journals.js [racineDesJournals] [fichierSortie]
//   racine par defaut : %USERPROFILE%\.vibe\logs\session\unified
//   sortie par defaut : ./analysis-report.json
//
// Le rapport JSON contient : totaux (tokens, cache hit, outils), perSession, topGlobalDups,
// topReadFiles, bigResults (>80 Ko), failedCmds, userMsgs.

const fs = require('fs');
const path = require('path');

const ROOT = process.argv[2] || path.join(process.env.USERPROFILE || 'C:\\Users\\Arnaud Mallard', '.vibe', 'logs', 'session', 'unified');
const OUT = process.argv[3] || path.join(__dirname, 'analysis-report.json');

function parsePayload(o) {
  let p = o.payload;
  if (typeof p === 'string') { try { p = JSON.parse(p); } catch (e) { /* garde la string */ } }
  return p;
}
function walk(dir, acc) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) walk(full, acc);
    else if (e.name.endsWith('.jsonl') && full.includes(path.sep + 'journal' + path.sep)) acc.push(full);
  }
  return acc;
}
function short(s, n) { return typeof s === 'string' && s.length > n ? s.slice(0, n) + '…' : s; }

const sessions = fs.readdirSync(ROOT, { withFileTypes: true }).filter(d => d.isDirectory()).map(d => d.name);
const T = { input: 0, output: 0, reasoning: 0, cached: 0, total: 0, calls: 0 };
const toolCount = {};
const globalDup = new Map();
const bigResults = [];
const readFileCount = {};
const failedCmds = [];
const userMsgs = [];
let toolResultBytes = 0, toolResultCount = 0, truncatedCount = 0;
const perSession = {};

for (const sess of sessions) {
  const files = walk(path.join(ROOT, sess), []).sort();
  const S = {
    files: files.length, lines: 0, llmCalls: 0, turns: 0,
    tokens: { input: 0, output: 0, reasoning: 0, cached: 0, total: 0 },
    maxInputTokens: 0, tools: {}, dupCalls: 0, failed: 0, truncated: 0,
    maxResultBytes: 0, maxResultCmd: '', reads: {}, bytes: 0,
  };
  const seenCalls = new Map();
  for (const f of files) {
    let raw; try { raw = fs.readFileSync(f, 'utf8'); } catch (e) { continue; }
    S.bytes += Buffer.byteLength(raw);
    for (const l of raw.split('\n')) {
      if (!l.trim()) continue;
      S.lines++;
      let o; try { o = JSON.parse(l); } catch (e) { continue; }
      const p = parsePayload(o);
      if (!p || typeof p !== 'object') continue;

      if (o.type === 'core_input' && p.input && p.input.command && Array.isArray(p.input.command.content)) {
        for (const item of p.input.command.content) {
          if (item && item.type === 'text' && item.text && p.input.command.type !== 'hook_completed') {
            S.turns++; userMsgs.push({ session: sess, text: item.text });
          }
        }
      }
      if (o.type === 'action_intent' && p.kind === 'tool' && p.request && p.request.call) {
        const call = p.request.call;
        const name = call.name || 'unknown';
        const args = call.arguments || {};
        const key = name + '||' + JSON.stringify(args);
        S.tools[name] = (S.tools[name] || 0) + 1;
        toolCount[name] = (toolCount[name] || 0) + 1;
        const c = seenCalls.get(key);
        if (c) { c.count++; if (c.count === 2) S.dupCalls++; }
        else seenCalls.set(key, { count: 1 });
        const g = globalDup.get(key);
        if (g) { g.count++; g.sessions.add(sess); } else globalDup.set(key, { count: 1, name, sample: short(JSON.stringify(args), 250), sessions: new Set([sess]) });
        if (name.endsWith('read_file')) {
          const rp = args.path || args.file_path || '';
          S.reads[rp] = (S.reads[rp] || 0) + 1;
          readFileCount[rp] = (readFileCount[rp] || 0) + 1;
        }
      }
      if (o.type === 'action_result' && p.result && p.result.result) {
        const res = p.result.result;
        if (res.usage && typeof res.usage.total_tokens === 'number') {
          const u = res.usage;
          S.llmCalls++; T.calls++;
          const map = { input_tokens: 'input', output_tokens: 'output', reasoning_tokens: 'reasoning', cached_input_tokens: 'cached', total_tokens: 'total' };
          for (const [k, kk] of Object.entries(map)) if (typeof u[k] === 'number') { S.tokens[kk] += u[k]; T[kk] += u[k]; }
          if (u.input_tokens > S.maxInputTokens) S.maxInputTokens = u.input_tokens;
        }
        if (res.type === 'success' || res.type === 'failure' || res.type === 'write') {
          toolResultCount++;
          const bytes = Buffer.byteLength(l);
          toolResultBytes += bytes;
          const sc = res.structured_content || {};
          if (res.type === 'failure' || (typeof sc.returncode === 'number' && sc.returncode !== 0)) {
            S.failed++;
            failedCmds.push({ session: sess, cmd: short(sc.command || '', 200), rc: sc.returncode, err: short(sc.stderr || '', 150) });
          }
          if (sc.was_truncated) { S.truncated++; truncatedCount++; }
          if (bytes > S.maxResultBytes) { S.maxResultBytes = bytes; S.maxResultCmd = short(sc.command || '', 200); }
          if (bytes > 80000) bigResults.push({ session: sess, bytes, cmd: short(sc.command || '', 250) });
        }
      }
    }
  }
  S.topDups = [...seenCalls.entries()].filter(([, v]) => v.count > 1)
    .map(([k, v]) => ({ name: k.split('||')[0], count: v.count, sample: short(k.split('||')[1], 200) }))
    .sort((a, b) => b.count - a.count).slice(0, 6);
  S.topReads = Object.entries(S.reads).sort((a, b) => b[1] - a[1]).slice(0, 6);
  S.topTools = Object.entries(S.tools).sort((a, b) => b[1] - a[1]).slice(0, 10);
  perSession[sess] = S;
}

const report = {
  generated: new Date().toISOString(),
  root: ROOT,
  totals: {
    sessions: sessions.length,
    llmCalls: T.calls,
    tokens: T,
    cacheHitRate: T.input > 0 ? +(T.cached / (T.cached + T.input)).toFixed(4) : null,
    toolCalls: Object.values(toolCount).reduce((a, b) => a + b, 0),
    toolCount: Object.fromEntries(Object.entries(toolCount).sort((a, b) => b[1] - a[1])),
    toolResultCount, toolResultBytes, avgResultBytes: Math.round(toolResultBytes / toolResultCount),
    truncatedCount, failedCount: failedCmds.length, userMessages: userMsgs.length,
  },
  perSession,
  topGlobalDups: [...globalDup.entries()].filter(([, v]) => v.count > 1)
    .map(([k, v]) => ({ name: v.name, count: v.count, sessions: v.sessions.size, sample: v.sample }))
    .sort((a, b) => b.count - a.count).slice(0, 25),
  topReadFiles: Object.entries(readFileCount).sort((a, b) => b[1] - a[1]).slice(0, 20),
  bigResults: bigResults.sort((a, b) => b.bytes - a.bytes).slice(0, 20),
  failedCmds: failedCmds.slice(0, 30),
  userMsgs: userMsgs.map(u => ({ session: u.session, text: short(u.text, 300) })),
};
fs.writeFileSync(OUT, JSON.stringify(report, null, 1));
console.log('rapport ecrit:', OUT);
console.log('sessions:', report.totals.sessions, '| appels LLM:', T.calls, '| tokens:', JSON.stringify(T), '| cache hit:', report.totals.cacheHitRate);
console.log('appels outils:', report.totals.toolCalls, '| resultats:', toolResultCount, '(' + (toolResultBytes / 1e6).toFixed(1) + ' Mo, moy ' + report.totals.avgResultBytes + ' o) | tronques:', truncatedCount, '| echecs:', failedCmds.length);
