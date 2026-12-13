/* 逃离家人 · 眼镜版核心逻辑（无 UI 依赖，可在 Node / 浏览器里单测） */
(function (root) {
  const ROOMS = {
    bedroom: { name: '卧室', desc: '床、衣柜、书桌。门被反锁了。', exits: ['hall'], hide: '衣柜' },
    hall: { name: '门厅', desc: '大门在南边，挂着五把锁。', exits: ['bedroom', 'living', 'kitchen', 'yard'], hide: '鞋柜' },
    living: { name: '客厅', desc: '沙发、电视，爸爸常在这儿。', exits: ['hall'], hide: '窗帘后' },
    kitchen: { name: '厨房', desc: '橱柜、餐桌，妈妈常在这儿。', exits: ['hall', 'basement'], hide: '储物柜' },
    yard: { name: '院子', desc: '草地、井盖、铁栅栏。', exits: ['hall'], hide: '灌木丛' },
    basement: { name: '地下室', desc: '一辆缺零件的车，还有大木箱。', exits: ['kitchen'], hide: '木箱' }
  };

  const LOCKS = [
    { id: 'white', name: '白锁', room: 'living' },
    { id: 'black', name: '黑锁', room: 'hall' },
    { id: 'red', name: '红锁', room: 'kitchen' },
    { id: 'yellow', name: '黄锁', room: 'basement' },
    { id: 'green', name: '绿锁', room: 'bedroom' }
  ];

  const DANGER_MAX = 3;

  function create() {
    const s = {
      room: 'bedroom',
      hidden: false,
      keys: [],
      danger: 0,
      over: null,
      message: '门被反锁了。按“搜”翻翻房间。'
    };

    const found = () => s.keys.length;

    function risk(n) {
      if (s.over) return;
      s.danger = Math.min(DANGER_MAX, s.danger + n);
      if (!s.hidden && s.danger >= DANGER_MAX) {
        s.over = 'lose';
        s.message = '脚步声到了门口——你被抓住了。';
      }
    }

    function unhide() {
      if (!s.hidden) return;
      s.hidden = false;
      s.message = '你从' + ROOMS[s.room].hide + '里出来。';
    }

    const api = {
      state: s,
      rooms: ROOMS,
      locks: LOCKS,
      dangerMax: DANGER_MAX,
      found,

      look() {
        if (s.over) return s.message;
        s.message = s.hidden
          ? '你躲在' + ROOMS[s.room].hide + '里，屏住呼吸。'
          : ROOMS[s.room].desc;
        return s.message;
      },

      search() {
        if (s.over) return s.message;
        if (s.hidden) { unhide(); risk(1); return s.message; }
        const hit = LOCKS.find((l) => l.room === s.room && s.keys.indexOf(l.id) < 0);
        if (hit) {
          s.keys.push(hit.id);
          s.message = '找到' + hit.name + '的钥匙（' + found() + '/5）。';
          if (found() === 5) s.message += ' 五把齐了，去大门。';
        } else {
          s.message = '这里没有新东西了。';
        }
        risk(1);
        return s.message;
      },

      hide() {
        if (s.over) return s.message;
        if (s.hidden) {
          unhide();
          risk(1);
          return s.message;
        }
        s.hidden = true;
        s.danger = 0;
        s.message = '你躲进' + ROOMS[s.room].hide + '，危险清零。';
        return s.message;
      },

      go(room) {
        if (s.over) return s.message;
        if (ROOMS[s.room].exits.indexOf(room) < 0) {
          s.message = '这里过不去。';
          return s.message;
        }
        if (room === 'yard') {
          if (found() < 5) {
            s.message = '大门锁着：需要五把钥匙（' + found() + '/5）。';
            return s.message;
          }
          s.room = 'yard';
          s.over = 'win';
          s.message = '五把锁全开了，你溜到了街上。';
          return s.message;
        }
        if (s.hidden) unhide();
        s.room = room;
        s.message = '你来到' + ROOMS[room].name + '。';
        risk(1);
        return s.message;
      },

      reset() {
        s.room = 'bedroom';
        s.hidden = false;
        s.keys = [];
        s.danger = 0;
        s.over = null;
        s.message = '门被反锁了。按“搜”翻翻房间。';
        return s;
      }
    };

    return api;
  }

  const lib = { create, ROOMS, LOCKS, DANGER_MAX };
  if (typeof module !== 'undefined' && module.exports) module.exports = lib;
  else root.EscapeCore = lib;
})(typeof window !== 'undefined' ? window : globalThis);
