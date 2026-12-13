<script def>{"navigationBarTitleText":"逃离家人"}</script>
<script setup>
const ROOMS = {
  bedroom: { name: '卧室', desc: '床、衣柜、书桌。门被反锁了。', exits: ['hall'], hide: '衣柜' },
  hall: { name: '门厅', desc: '大门在南边，挂着五把锁。', exits: ['bedroom', 'living', 'kitchen', 'yard'], hide: '鞋柜' },
  living: { name: '客厅', desc: '沙发、电视，爸爸常在这儿。', exits: ['hall'], hide: '窗帘后' },
  kitchen: { name: '厨房', desc: '橱柜、餐桌，妈妈常在这儿。', exits: ['hall', 'basement'], hide: '储物柜' },
  basement: { name: '地下室', desc: '缺零件的车，还有大木箱。', exits: ['kitchen'], hide: '木箱' },
  yard: { name: '院子', desc: '草地、井盖、铁栅栏。', exits: ['hall'], hide: '灌木丛' }
};
const LOCKS = [
  { id: 'white', name: '白锁', room: 'living' },
  { id: 'black', name: '黑锁', room: 'hall' },
  { id: 'red', name: '红锁', room: 'kitchen' },
  { id: 'yellow', name: '黄锁', room: 'basement' },
  { id: 'green', name: '绿锁', room: 'bedroom' }
];
const MAX = 3;

export default {
  data() {
    return {
      room: 'bedroom',
      hidden: false,
      keys: [],
      danger: 0,
      over: '',
      msg: '门被反锁了。先搜一下。',
      roomName: '卧室',
      exits: [{ key: 'hall', label: '去 门厅' }],
      pips: '○○○'
    };
  },
  methods: {
    sync() {
      this.roomName = ROOMS[this.room].name;
      this.exits = ROOMS[this.room].exits.map((k) => ({ key: k, label: '去 ' + ROOMS[k].name }));
      let p = '';
      for (let i = 0; i < MAX; i++) p += i < this.danger ? '●' : '○';
      this.pips = p;
    },
    risk(n) {
      this.danger = Math.min(MAX, this.danger + n);
      if (!this.hidden && this.danger >= MAX) {
        this.over = 'lose';
        this.msg = '脚步声到了门口——你被抓住了。';
      }
    },
    unhide() {
      if (this.hidden) {
        this.hidden = false;
        this.msg = '你从' + ROOMS[this.room].hide + '里出来。';
      }
    },
    onSearch() {
      if (this.over) return;
      if (this.hidden) { this.unhide(); this.risk(1); this.sync(); return; }
      const hit = LOCKS.find((l) => l.room === this.room && this.keys.indexOf(l.id) < 0);
      if (hit) {
        this.keys.push(hit.id);
        this.msg = '找到' + hit.name + '钥匙（' + this.keys.length + '/5）。';
        if (this.keys.length === 5) this.msg += ' 五把齐了，去大门。';
      } else {
        this.msg = '这里没有新东西了。';
      }
      this.risk(1);
      this.sync();
    },
    onHide() {
      if (this.over) return;
      if (this.hidden) { this.unhide(); this.risk(1); this.sync(); return; }
      this.hidden = true;
      this.danger = 0;
      this.msg = '你躲进' + ROOMS[this.room].hide + '，危险清零。';
      this.sync();
    },
    go0() { this.doGo(0); },
    go1() { this.doGo(1); },
    go2() { this.doGo(2); },
    go3() { this.doGo(3); },
    doGo(i) {
      const ex = this.exits[i];
      const to = ex ? ex.key : '';
      if (this.over || !to) return;
      if (ROOMS[this.room].exits.indexOf(to) < 0) { this.msg = '这里过不去。'; this.sync(); return; }
      if (to === 'yard') {
        if (this.keys.length < 5) { this.msg = '大门锁着：' + this.keys.length + '/5 把钥匙。'; this.sync(); return; }
        this.room = 'yard';
        this.over = 'win';
        this.msg = '五把锁全开了，你溜到了街上。';
        this.sync();
        return;
      }
      if (this.hidden) this.unhide();
      this.room = to;
      this.msg = '你来到' + ROOMS[to].name + '。';
      this.risk(1);
      this.sync();
    },
    onReset() {
      this.room = 'bedroom';
      this.hidden = false;
      this.keys = [];
      this.danger = 0;
      this.over = '';
      this.msg = '门被反锁了。先搜一下。';
      this.sync();
    }
  }
};
</script>

<page>
  <view class="wrap">
    <view class="hud">
      <text class="room">{{roomName}}</text>
      <text class="pips">危险 {{pips}}</text>
    </view>

    <view class="msg">
      <text>{{msg}}</text>
    </view>

    <view class="keys">
      <text>钥匙 {{keys.length}}/5 {{hidden ? ' · 藏身中' : ''}}</text>
    </view>

    <view class="acts" if="{{!over}}">
      <view class="btn" @tap="onSearch"><text>搜 索</text></view>
      <view class="btn" @tap="onHide"><text>{{hidden ? '出 来' : '躲 起 来'}}</text></view>
    </view>

    <view class="exits" if="{{!over}}">
      <view class="btn small" if="{{exits.length > 0}}" @tap="go0"><text>{{exits[0].label}}</text></view>
      <view class="btn small" if="{{exits.length > 1}}" @tap="go1"><text>{{exits[1].label}}</text></view>
      <view class="btn small" if="{{exits.length > 2}}" @tap="go2"><text>{{exits[2].label}}</text></view>
      <view class="btn small" if="{{exits.length > 3}}" @tap="go3"><text>{{exits[3].label}}</text></view>
    </view>

    <view class="over" if="{{over}}">
      <text>{{over === 'win' ? '逃出去了' : '被抓住了'}}</text>
      <view class="btn" @tap="onReset"><text>再来一次</text></view>
    </view>
  </view>
</page>

<style>
.wrap { display: flex; flex-direction: column; height: 100%; padding: 12px 14px; background: #000; color: #e8f5e9; }
.hud { display: flex; flex-direction: row; justify-content: space-between; align-items: center; }
.room { font-size: 26px; font-weight: 600; letter-spacing: 1px; }
.pips { font-size: 16px; opacity: 0.85; }
.msg { margin: 14px 0; font-size: 19px; line-height: 1.6; min-height: 3.2em; }
.keys { font-size: 15px; opacity: 0.75; margin-bottom: 10px; }
.acts { display: flex; flex-direction: row; gap: 8px; }
.exits { display: flex; flex-direction: column; margin-top: 8px; gap: 6px; }
.btn { flex: 1; border: 1px solid #6f8f74; border-radius: 8px; padding: 12px 10px; text-align: center; font-size: 18px; }
.btn.small { padding: 9px 10px; font-size: 16px; }
.over { margin-top: 12px; display: flex; flex-direction: column; gap: 10px; font-size: 20px; }
</style>
