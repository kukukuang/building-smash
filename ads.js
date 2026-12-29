/* 광고 연결부. 광고 ID가 채워지지 않으면 아무 일도 하지 않는다.
   값은 build.sh가 환경 변수 ADSENSE_CLIENT, ADSENSE_SLOT으로 채운다. */
(() => {
  const CLIENT = '__ADSENSE_CLIENT__', SLOT = '__ADSENSE_SLOT__';
  if (!/^ca-pub-\d+$/.test(CLIENT)) return;
  const game = document.currentScript?.dataset.page === 'game';
  const q = window.adsbygoogle = window.adsbygoogle || [];
  const s = document.createElement('script');
  s.async = true;
  s.crossOrigin = 'anonymous';
  s.src = 'https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=' + CLIENT;
  if (game) {
    s.dataset.adClient = CLIENT;
    s.dataset.adFrequencyHint = '60s';
    /* 주소 끝에 ?adtest 를 붙이면 시험용 광고가 나온다 */
    if (/[?&]adtest\b/.test(location.search)) s.dataset.adbreakTest = 'on';
  }
  document.head.append(s);

  if (!game) {
    /* 소개 페이지의 본문 광고 */
    if (/^\d+$/.test(SLOT)) document.querySelectorAll('.ad').forEach(box => {
      box.hidden = false;
      const i = document.createElement('ins');
      i.className = 'adsbygoogle';
      i.style.display = 'block';
      Object.assign(i.dataset, { adClient: CLIENT, adSlot: SLOT, adFormat: 'auto', fullWidthResponsive: 'true' });
      box.append(i);
      q.push({});
    });
    return;
  }

  /* 게임 광고: Google Ad Placement API */
  const push = function (o) { q.push(o); };
  window.adBreak = window.adConfig = push;
  push({ preloadAdBreaks: 'on', sound: 'on' });
  let hook = { before() {}, after() {} }, plays = 0;
  window.GAME_ADS = {
    init(h) { hook = h; },
    /* 세 판에 한 번, '다시 하기'를 눌렀을 때 전면 광고 */
    between(go) {
      let done = false, shown = false;
      const fin = () => { if (!done) { done = true; go(); } };
      if (++plays % 3) return fin();
      push({ type: 'next', name: 'restart', beforeAd() { shown = true; hook.before(); }, afterAd() { hook.after(); }, adBreakDone: fin });
      /* 광고 차단기 때문에 응답이 없으면 그냥 시작한다 */
      setTimeout(() => { if (!shown) fin(); }, 1500);
    },
    /* 끝까지 본 사람에게만 보상. ready는 볼 수 있는 광고가 있을 때만 불린다 */
    reward(ready, viewed) {
      push({ type: 'reward', name: 'double-coin', beforeAd() { hook.before(); }, afterAd() { hook.after(); }, beforeReward: ready, adDismissed() {}, adViewed: viewed });
    }
  };
})();
