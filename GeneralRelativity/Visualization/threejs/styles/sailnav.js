// Sail navigation style: a solar sail's true flight and the errors of inertial navigators that integrate the same
// accelerometer and clock with different physics (Navigation.NavigationComparison). Drawn with GRPlot into the WebGL image:
//   header: mission, time, distance, speed, clock lag, Newtonian error
//   map (left): top-down trajectory, bodies, the error vectors at the spacecraft and the Newtonian navigator's believed path,
//               both magnified
//   plots (right): error against time by cause (log), the Newtonian error as radial / along-track / cross-track, speed and
//                  clock lag
// Every region is laid out in its own box, so labels never overlap the plots.
(function () {
  const DAY = 86400;
  const SENSORS = [0, 1e-12, 1e-10, 1e-8];

  function norm(a) { return Math.hypot(a[0], a[1], a[2]); }
  function dot(a, b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }
  function cross(a, b) { return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]; }
  // Radial, along-track (in-track) and cross-track components of e at state (x, v).
  function ric(e, x, v) {
    const rh = x.map((c) => c / norm(x));
    const h = cross(x, v), hn = norm(h) || 1;
    const ch = h.map((c) => c / hn);
    const ih = cross(ch, rh);
    return [dot(e, rh), dot(e, ih), dot(e, ch)];
  }
  function sci(v, d = 2) {
    if (!Number.isFinite(v)) return '—';
    if (v === 0) return '0';
    const a = Math.abs(v);
    if (a >= 0.01 && a < 1e5) return v.toFixed(a >= 100 ? 0 : a >= 10 ? 1 : 2);
    return GRPlot.label(+v.toPrecision(d + 1));
  }
  function length(m) {
    const a = Math.abs(m);
    if (a < 1e-3) return (m * 1e6).toFixed(1) + ' µm';
    if (a < 1) return (m * 1e3).toFixed(a < 0.01 ? 2 : 1) + ' mm';
    if (a < 1e3) return m.toFixed(a < 10 ? 2 : 1) + ' m';
    if (a < 1e6) return (m / 1e3).toFixed(a < 1e4 ? 2 : 1) + ' km';
    return Math.round(m / 1e3).toLocaleString('en-US') + ' km';
  }
  function duration(s) {
    const a = Math.abs(s);
    if (a < 1e-6) return (s * 1e9).toFixed(1) + ' ns';
    if (a < 1e-3) return (s * 1e6).toFixed(1) + ' µs';
    if (a < 1) return (s * 1e3).toFixed(2) + ' ms';
    return s.toFixed(3) + ' s';
  }
  // Ellipsize text to a pixel width.
  function fit(g, text, width) {
    if (g.measureText(text).width <= width) return text;
    let lo = 0, hi = text.length;
    while (hi - lo > 1) { const mid = (lo + hi) >> 1; if (g.measureText(text.slice(0, mid) + '…').width <= width) lo = mid; else hi = mid; }
    return text.slice(0, lo) + '…';
  }

  window.GRStyles = window.GRStyles || [];
  window.GRStyles.push({
    id: 'sailnav',
    label: 'Sail navigation errors',
    order: 9,
    description: 'A solar sail\'s true (geodesic) flight and the errors of inertial navigators fed the same accelerometer and clock: Newtonian (Euclidean space, absolute time), geodesic, and five that each leave out one relativistic effect. The map magnifies the error vectors at the spacecraft; the plots show the error against time by cause. Play to fly the mission.',
    options: [
      { id: 'magnify', label: 'error magnification (log10)', type: 'range', min: 0, max: 9, step: 0.1, value: 0, help: '0: automatic, so the largest Newtonian error is an eighth of the map' },
      { id: 'zoom', label: 'map zoom', type: 'range', min: 1, max: 40, step: 0.5, value: 1, help: 'Above 1 the map follows the spacecraft' },
      { id: 'ghost', label: 'Newtonian believed path', type: 'checkbox', value: 1, help: 'Where the Newtonian navigator thinks the spacecraft has been, with the error magnified' },
      { id: 'vectors', label: 'error vectors', type: 'checkbox', value: 1 },
      { id: 'sensor', label: 'accelerometer bias reference', type: 'select', value: 2,
        choices: [{ value: 0, label: 'none' }, { value: 1, label: '1e-12 m/s² (beyond today)' }, { value: 2, label: '1e-10 m/s² (best space accelerometers)' }, { value: 3, label: '1e-8 m/s² (navigation grade)' }],
        help: 'Error that a constant accelerometer bias alone would cause, ½ b t²: what any navigator, Newtonian or geodesic, suffers' },
      { id: 'which', label: 'navigators', type: 'select', value: 0, choices: [{ value: 0, label: 'all' }, { value: 1, label: 'Newtonian and geodesic' }] },
    ],
    available(data) {
      return data.records && data.records.sailNav && data.records.sailNavSample ? null : 'needs a sail navigation scene (Examples.SolarSailCislunar, SolarSailSundiver)';
    },
    create(ctx) {
      const { THREE, data, options, controls } = ctx;
      const head = data.records.sailNav[0];
      const S = data.records.sailNavSample.slice().sort((a, b) => a.t - b.t);
      const nNav = head.navigators.length;
      const helio = head.frame === 'sun';
      const unit = helio ? head.au : 1e3, unitName = helio ? 'AU' : '1000 km';
      const t = S.map((s) => s.t);
      const t0 = t[0], t1 = t[t.length - 1];
      ctx.setTimeRange(t0, t1);
      controls.enabled = false;
      // Per navigator: error size over time, the largest, and whether it is identically zero.
      const err = Array.from({ length: nNav }, (_, k) => S.map((s) => norm(s.dx[k])));
      const errMax = err.map((e) => Math.max(...e));
      const newtonIndex = head.navigators.findIndex((n) => /newton/i.test(n));
      const geodesicIndex = head.navigators.findIndex((n) => /geodesic/i.test(n));
      const ricNewton = S.map((s) => ric(s.dx[Math.max(newtonIndex, 0)], s.x, s.v));
      const speed = S.map((s) => norm(s.v));
      const extent = 1.08 * Math.max(...S.map((s) => norm(s.x)), helio ? head.au : head.moonDistance + head.moonRadius, 1);
      const layer = GRPlot.layer(ctx);
      let lastKey = '';

      function index(clock) {
        let lo = 0, hi = t.length - 1;
        if (clock <= t[0]) return 0;
        if (clock >= t[hi]) return hi;
        while (hi - lo > 1) { const mid = (lo + hi) >> 1; if (t[mid] <= clock) lo = mid; else hi = mid; }
        return lo;
      }
      function shown(k) {
        if (Math.round(options.which) === 1) return k === newtonIndex || k === geodesicIndex;
        return true;
      }
      function magnification() {
        if (options.magnify > 0) return Math.pow(10, options.magnify);
        const m = errMax[newtonIndex] || Math.max(...errMax);
        return m > 0 ? 0.125 * extent / m : 1;
      }

      function draw(r) {
        const i = index(ctx.clock);
        const { w, h, u } = layer.begin(r);
        const key = [i, w, h, JSON.stringify(options)].join('|');
        if (key === lastKey) return;
        lastKey = key;
        const g = layer.g;
        g.save();
        g.fillStyle = '#0b0e14';
        g.fillRect(0, 0, w, h);
        const s = S[i], days = (s.t - t0) / DAY;
        const pad = 14 * u;

        // Header.
        g.fillStyle = '#e6e9ef';
        g.font = `600 ${Math.round(16 * u)}px system-ui, sans-serif`;
        g.textBaseline = 'top'; g.textAlign = 'left';
        g.fillText(fit(g, head.title || 'Solar sail navigation', w - 2 * pad), pad, pad);
        g.font = `${Math.round(11.5 * u)}px system-ui, sans-serif`;
        g.fillStyle = '#8a93a6';
        g.fillText(fit(g, head.description || '', w - 2 * pad), pad, pad + 22 * u);
        const stats = [
          ['time', `${days.toFixed(1)} d`],
          [helio ? 'distance from the Sun' : 'distance from Earth', helio ? (norm(s.x) / head.au).toFixed(3) + ' AU' : length(norm(s.x))],
          ['speed', (norm(s.v) / 1e3).toFixed(2) + ' km/s'],
          ['clock − coordinate time', duration(s.tau - s.t)],
          ['Newtonian navigator error', length(err[newtonIndex][i])],
          ['geodesic navigator error', geodesicIndex >= 0 ? length(err[geodesicIndex][i]) : '—'],
        ];
        let sx = pad;
        const sy = pad + 42 * u;
        for (const [k, v] of stats) {
          g.font = `${Math.round(10.5 * u)}px system-ui, sans-serif`;
          const kw = g.measureText(k).width;
          g.font = `600 ${Math.round(13.5 * u)}px system-ui, sans-serif`;
          const vw = g.measureText(v).width;
          const cw = Math.max(kw, vw) + 18 * u;
          if (sx + cw > w - pad) break;
          g.fillStyle = '#151a24'; g.fillRect(sx, sy, cw - 8 * u, 38 * u);
          g.fillStyle = '#8a93a6'; g.font = `${Math.round(10.5 * u)}px system-ui, sans-serif`; g.fillText(k, sx + 5 * u, sy + 4 * u);
          g.fillStyle = /Newtonian/.test(k) ? '#ff8a7a' : '#e6e9ef'; g.font = `600 ${Math.round(13.5 * u)}px system-ui, sans-serif`; g.fillText(v, sx + 5 * u, sy + 18 * u);
          sx += cw;
        }
        const top = sy + 48 * u;

        // Layout: map left and plots right on a wide view, stacked on a tall one.
        const wide = w > 1.15 * (h - top);
        const mapBox = wide
          ? { x: pad, y: top, w: Math.min(0.5 * w, h - top - pad), h: Math.min(0.5 * w, h - top - pad) }
          : { x: pad, y: top, w: w - 2 * pad, h: Math.min(w - 2 * pad, 0.5 * (h - top)) };
        const rightX = wide ? mapBox.x + mapBox.w + 70 * u : pad + 62 * u;
        const rightTop = wide ? top : mapBox.y + mapBox.h + 14 * u;
        const rightW = w - rightX - pad - (wide ? 52 * u : 52 * u);
        drawMap(g, mapBox, i, u);
        drawPlots(g, { x: rightX, y: rightTop, w: rightW, h: h - rightTop - pad }, i, u);
        g.restore();
      }

      function drawMap(g, box, i, u) {
        const s = S[i];
        const zoom = Math.max(1, options.zoom);
        const half = extent / zoom;
        const cx = zoom > 1 ? s.x[0] : 0, cy = zoom > 1 ? s.x[1] : 0;
        const X = (x) => box.x + box.w / 2 + (x - cx) / half * box.w / 2;
        const Y = (y) => box.y + box.h / 2 - (y - cy) / half * box.h / 2;
        const px = box.w / 2 / half;
        g.save();
        g.fillStyle = '#07090e'; g.fillRect(box.x, box.y, box.w, box.h);
        g.strokeStyle = 'rgba(255,255,255,0.18)'; g.lineWidth = Math.max(1, u); g.strokeRect(box.x, box.y, box.w, box.h);
        g.beginPath(); g.rect(box.x, box.y, box.w, box.h); g.clip();
        const circle = (x, y, rad, fill, stroke, dash) => {
          g.beginPath(); g.arc(X(x), Y(y), rad, 0, 2 * Math.PI);
          if (fill) { g.fillStyle = fill; g.fill(); }
          if (stroke) { g.strokeStyle = stroke; g.setLineDash(dash || []); g.lineWidth = Math.max(1, u); g.stroke(); g.setLineDash([]); }
        };
        // Bodies.
        if (helio) {
          circle(0, 0, head.au * px, null, 'rgba(120,160,255,0.35)', [4 * u, 4 * u]);
          g.fillStyle = 'rgba(120,160,255,0.7)'; g.font = `${Math.round(10.5 * u)}px system-ui, sans-serif`; g.textAlign = 'left'; g.textBaseline = 'bottom';
          g.fillText("Earth's orbit, 1 AU", X(0.72 * head.au), Y(0.72 * head.au));
          circle(0, 0, Math.max(head.centralRadius * px, 6 * u), '#ffd36b');
        } else {
          if (head.moonDistance > 0) {
            circle(0, 0, head.moonDistance * px, null, 'rgba(255,255,255,0.18)', [4 * u, 4 * u]);
            if (head.sphereOfInfluence > 0) circle(s.moon[0], s.moon[1], head.sphereOfInfluence * px, null, 'rgba(200,200,200,0.35)', [2 * u, 3 * u]);
            const mr = Math.max(head.moonRadius * px, 3.5 * u);
            circle(s.moon[0], s.moon[1], mr, '#b9bec8');
            // Label on whichever side of the Moon has room inside the map.
            const onLeft = X(s.moon[0]) > box.x + box.w - 60 * u;
            g.fillStyle = '#b9bec8'; g.font = `${Math.round(10.5 * u)}px system-ui, sans-serif`; g.textAlign = onLeft ? 'right' : 'left'; g.textBaseline = 'middle';
            g.fillText('Moon', X(s.moon[0]) + (onLeft ? -1 : 1) * (mr + 4 * u), Y(s.moon[1]));
          }
          circle(0, 0, Math.max(head.centralRadius * px, 4.5 * u), '#3b82f6');
          // Sunlight direction, as a compass in the top-left corner: the light travels away from the Sun.
          const sd = norm(s.sun) || 1, ux = -s.sun[0] / sd, uy = -s.sun[1] / sd;
          const ccx = box.x + 34 * u, ccy = box.y + 34 * u, len = 20 * u;
          g.strokeStyle = '#ffd36b'; g.fillStyle = '#ffd36b'; g.lineWidth = 1.6 * u;
          g.beginPath(); g.moveTo(ccx - ux * len, ccy + uy * len); g.lineTo(ccx + ux * len, ccy - uy * len); g.stroke();
          const ex = ccx + ux * len, ey = ccy - uy * len, ang = Math.atan2(-uy, ux);
          g.beginPath(); g.moveTo(ex, ey); g.lineTo(ex - 7 * u * Math.cos(ang - 0.45), ey - 7 * u * Math.sin(ang - 0.45));
          g.lineTo(ex - 7 * u * Math.cos(ang + 0.45), ey - 7 * u * Math.sin(ang + 0.45)); g.closePath(); g.fill();
          g.font = `${Math.round(10.5 * u)}px system-ui, sans-serif`; g.textAlign = 'left'; g.textBaseline = 'middle';
          g.fillText('sunlight', box.x + 62 * u, ccy);
        }
        // Trajectory: whole path faint, flown part bright.
        g.lineWidth = 1.2 * u;
        g.strokeStyle = 'rgba(230,233,239,0.22)';
        g.beginPath(); S.forEach((p, j) => (j ? g.lineTo(X(p.x[0]), Y(p.x[1])) : g.moveTo(X(p.x[0]), Y(p.x[1])))); g.stroke();
        g.strokeStyle = 'rgba(230,233,239,0.85)';
        g.beginPath(); for (let j = 0; j <= i; j++) { const p = S[j]; if (j) g.lineTo(X(p.x[0]), Y(p.x[1])); else g.moveTo(X(p.x[0]), Y(p.x[1])); } g.stroke();
        const M = magnification();
        // Where the Newtonian navigator believes the spacecraft has been, its error magnified.
        if (options.ghost && newtonIndex >= 0) {
          g.strokeStyle = head.navigatorColors[newtonIndex]; g.lineWidth = 1.4 * u; g.setLineDash([5 * u, 4 * u]);
          g.beginPath();
          for (let j = 0; j <= i; j++) {
            const p = S[j], e = p.dx[newtonIndex];
            const x = X(p.x[0] + M * e[0]), y = Y(p.x[1] + M * e[1]);
            if (j) g.lineTo(x, y); else g.moveTo(x, y);
          }
          g.stroke(); g.setLineDash([]);
        }
        // Error vectors at the spacecraft.
        if (options.vectors) {
          for (let k = 0; k < nNav; k++) {
            if (!shown(k) || errMax[k] === 0) continue;
            const e = s.dx[k], x0 = X(s.x[0]), y0 = Y(s.x[1]), x1 = X(s.x[0] + M * e[0]), y1 = Y(s.x[1] + M * e[1]);
            const len = Math.hypot(x1 - x0, y1 - y0);
            if (len < 1) continue;
            g.strokeStyle = head.navigatorColors[k]; g.fillStyle = head.navigatorColors[k]; g.lineWidth = (k === newtonIndex ? 2.4 : 1.6) * u;
            g.beginPath(); g.moveTo(x0, y0); g.lineTo(x1, y1); g.stroke();
            const a = Math.atan2(y1 - y0, x1 - x0), hs = Math.min(8 * u, len / 2);
            g.beginPath(); g.moveTo(x1, y1); g.lineTo(x1 - hs * Math.cos(a - 0.4), y1 - hs * Math.sin(a - 0.4)); g.lineTo(x1 - hs * Math.cos(a + 0.4), y1 - hs * Math.sin(a + 0.4)); g.closePath(); g.fill();
          }
        }
        // Spacecraft.
        g.fillStyle = s.shadow ? '#6b7280' : '#ffffff';
        g.beginPath(); g.arc(X(s.x[0]), Y(s.x[1]), 4 * u, 0, 2 * Math.PI); g.fill();
        g.restore();
        // Captions under the map (outside the clipped box).
        g.save();
        g.font = `${Math.round(11 * u)}px system-ui, sans-serif`;
        g.fillStyle = '#c9d1e0'; g.textAlign = 'left'; g.textBaseline = 'top';
        const scaleM = GRPlot.ticks(0, half * 0.6, 2)[1] || half * 0.3;
        const sbx = box.x + 10 * u, sby = box.y + box.h - 18 * u;
        g.strokeStyle = '#c9d1e0'; g.lineWidth = 1.5 * u;
        g.beginPath(); g.moveTo(sbx, sby); g.lineTo(sbx + scaleM * px, sby); g.stroke();
        g.fillText(helio ? `${+(scaleM / head.au).toPrecision(2)} AU` : length(scaleM), sbx, sby + 3 * u);
        g.textAlign = 'right';
        g.fillText(`errors × ${GRPlot.label(+M.toPrecision(2))}`, box.x + box.w - 10 * u, sby + 3 * u);
        g.restore();
      }

      function drawPlots(g, box, i, u) {
        // Navigator key: two columns above the plots.
        const entries = head.navigators.map((n, k) => ({
          label: n + (errMax[k] === 0 ? ' (exactly 0)' : ''), colour: head.navigatorColors[k], dash: errMax[k] === 0 ? [3 * u, 3 * u] : null,
        }));
        const half = Math.ceil(nNav / 2);
        GRPlot.legend(g, box.x - 50 * u, box.y + 8 * u, entries.slice(0, half), u);
        GRPlot.legend(g, box.x + box.w / 2, box.y + 8 * u, entries.slice(half), u);
        // Three plots. Each has a title row above (title left, its own key right) and axis labels below; nothing is drawn
        // inside a plot but its curves.
        const titleH = 24 * u, axisH = 44 * u;
        const plotsTop = box.y + half * 16 * u + 10 * u + titleH;
        const avail = box.y + box.h - plotsTop - axisH;
        const ph = Math.max((avail - 2 * (axisH + titleH)) / 3, 40 * u);
        const boxes = [0, 1, 2].map((k) => ({ x: box.x, y: plotsTop + k * (ph + axisH + titleH), w: box.w, h: ph }));
        const days = t.map((v) => (v - t0) / DAY);
        const dNow = (t[i] - t0) / DAY, dEnd = days[days.length - 1] || 1;
        // Title at the left of the row above a plot, the key at its right; the title gets what room the key leaves.
        const header = (b, text, keys) => {
          g.save();
          g.font = `${Math.round(11 * u)}px system-ui, sans-serif`;
          g.textBaseline = 'middle';
          const y = b.y - titleH / 2;
          let x = b.x + b.w + 40 * u;
          for (const k of keys.slice().reverse()) {
            const tw = g.measureText(k.label).width;
            x -= tw;
            g.fillStyle = '#c9d1e0'; g.textAlign = 'left'; g.fillText(k.label, x, y);
            x -= 22 * u;
            g.strokeStyle = k.colour; g.lineWidth = 2 * u; g.setLineDash(k.dash || []);
            g.beginPath(); g.moveTo(x, y); g.lineTo(x + 16 * u, y); g.stroke(); g.setLineDash([]);
            x -= 12 * u;
          }
          g.fillStyle = '#e6e9ef'; g.font = `600 ${Math.round(12 * u)}px system-ui, sans-serif`; g.textAlign = 'left';
          g.fillText(fit(g, text, Math.max(x - (b.x - 50 * u) - 10 * u, 40 * u)), b.x - 50 * u, y);
          g.restore();
        };
        const cursor = (b, map) => {
          g.save(); g.strokeStyle = 'rgba(255,255,255,0.5)'; g.lineWidth = u; g.setLineDash([3 * u, 3 * u]);
          g.beginPath(); g.moveTo(map.X(dNow), b.y); g.lineTo(map.X(dNow), b.y + b.h); g.stroke(); g.restore();
        };

        // 1. Error against time, by cause.
        const b1 = boxes[0];
        const bias = SENSORS[Math.round(options.sensor)] || 0;
        const sensorCurve = bias > 0 ? t.map((v) => 0.5 * bias * (v - t0) ** 2) : null;
        const positive = [];
        for (let k = 0; k < nNav; k++) if (shown(k) && errMax[k] > 0) for (const v of err[k]) if (v > 0) positive.push(v);
        const hi = Math.max(...positive, sensorCurve ? sensorCurve[sensorCurve.length - 1] : 0, 1e-6) * 2;
        const lo = Math.max(hi * 1e-7, Math.min(...positive.filter((v) => v > hi * 1e-7), hi / 10));
        header(b1, 'Position error against the truth', sensorCurve ? [{ label: `bias ${GRPlot.label(bias)} m/s² alone`, colour: '#8a93a6', dash: [6 * u, 4 * u] }] : []);
        const m1 = GRPlot.axes(g, b1, { lo: 0, hi: dEnd, label: 'days' }, { lo, hi, log: true, label: 'error (m)' }, u);
        if (sensorCurve) GRPlot.line(g, m1, days, sensorCurve.map((v) => (v > 0 ? v : NaN)), { colour: '#8a93a6', dash: [6 * u, 4 * u], width: 1.5 * u }, b1);
        for (let k = 0; k < nNav; k++) {
          if (!shown(k) || errMax[k] === 0) continue;
          GRPlot.line(g, m1, days, err[k].map((v) => (v > 0 ? v : NaN)), { colour: head.navigatorColors[k], width: (k === newtonIndex ? 2.4 : 1.6) * u }, b1);
        }
        cursor(b1, m1);

        // 2. Newtonian error components.
        const b2 = boxes[1];
        const comps = [0, 1, 2].map((c) => ricNewton.map((e) => e[c]));
        const cmax = Math.max(1e-9, ...comps.flat().map(Math.abs)) * 1.1;
        const scale = cmax >= 2e3 ? 1e3 : 1, sname = scale === 1e3 ? 'km' : 'm';
        const ccol = ['#ff6b6b', '#ffb454', '#6ad0ff'];
        header(b2, 'Newtonian error', [{ label: 'radial', colour: ccol[0] }, { label: 'along-track', colour: ccol[1] }, { label: 'cross-track', colour: ccol[2] }]);
        const m2 = GRPlot.axes(g, b2, { lo: 0, hi: dEnd, label: 'days' }, { lo: -cmax / scale, hi: cmax / scale, label: sname }, u);
        comps.forEach((cv, c) => GRPlot.line(g, m2, days, cv.map((v) => v / scale), { colour: ccol[c], width: 1.6 * u }, b2));
        cursor(b2, m2);

        // 3. Speed, and the clock lag on its own right-hand axis.
        const b3 = boxes[2];
        const vmax = Math.max(...speed) / 1e3 * 1.08;
        const lag = S.map((p) => p.tau - p.t);
        const lagMin = Math.min(...lag, 0), lagMax = Math.max(...lag, 0);
        const lagScale = Math.abs(lagMin) >= 0.1 ? 1 : Math.abs(lagMin) >= 1e-4 ? 1e-3 : 1e-6;
        const lagName = lagScale === 1 ? 's' : lagScale === 1e-3 ? 'ms' : 'µs';
        header(b3, 'Speed and clock lag', [{ label: 'speed (km/s, left)', colour: '#e6e9ef' }, { label: `τ − t (${lagName}, right)`, colour: '#c792ea', dash: [6 * u, 3 * u] }]);
        const m3 = GRPlot.axes(g, b3, { lo: 0, hi: dEnd, label: 'days' }, { lo: 0, hi: vmax, label: 'km/s' }, u);
        GRPlot.line(g, m3, days, speed.map((v) => v / 1e3), { colour: '#e6e9ef', width: 1.8 * u }, b3);
        const lo3 = lagMin / lagScale * 1.08, hi3 = Math.max(lagMax / lagScale, 0) + 1e-12;
        const Ylag = (v) => b3.y + b3.h * (1 - (v - lo3) / (hi3 - lo3));
        g.save(); g.beginPath(); g.rect(b3.x, b3.y, b3.w, b3.h); g.clip();
        g.strokeStyle = '#c792ea'; g.lineWidth = 1.8 * u; g.setLineDash([6 * u, 3 * u]);
        g.beginPath(); lag.forEach((v, j) => { const x = m3.X(days[j]), y = Ylag(v / lagScale); if (j) g.lineTo(x, y); else g.moveTo(x, y); }); g.stroke();
        g.restore();
        g.save(); g.fillStyle = '#c792ea'; g.font = `${Math.round(11 * u)}px system-ui, sans-serif`; g.textAlign = 'left'; g.textBaseline = 'middle';
        for (const v of GRPlot.ticks(lo3, hi3, 3)) g.fillText(`${+v.toPrecision(3)}`, b3.x + b3.w + 5 * u, Ylag(v));
        g.restore();
        cursor(b3, m3);
      }

      return {
        group: new THREE.Group(),
        ownClock: true,
        hidesTracks: true,
        hidesBodies: true,
        render(r) { draw(r); layer.render(r); },
        readout() {
          const i = index(ctx.clock), s = S[i];
          const lines = [`t = ${((s.t - t0) / DAY).toFixed(2)} days, clock lag ${duration(s.tau - s.t)}`, `speed ${(norm(s.v) / 1e3).toFixed(3)} km/s, |alpha| ${sci(norm(s.alpha) * 1e3)} mm/s²${s.shadow ? ' (shadow)' : ''}`];
          head.navigators.forEach((n, k) => lines.push(`${n}: ${length(err[k][i])}`));
          return lines;
        },
        onOption() { lastKey = ''; return true; },
        dispose() { layer.dispose(); controls.enabled = true; },
      };
    },
  });
})();
