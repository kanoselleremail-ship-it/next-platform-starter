(function(){
  const root = document.getElementById('hud');
  const q = (id)=>document.getElementById(id);

  function clamp(n,min,max){return Math.max(min,Math.min(max,n));}
  function setBar(fillEl, val){
    const pct = clamp(val,0,100);
    fillEl.style.width = pct + '%';
  }

  window.addEventListener('message', (e)=>{
    const data = e.data || {};
    if (data.type === 'toggle'){
      if (data.show) root.classList.remove('hidden');
      else root.classList.add('hidden');
      return;
    }

    if (data.type === 'update'){
      if (!root.classList.contains('hidden')){
        if (typeof data.health === 'number'){
          setBar(q('healthFill'), data.health);
          q('healthVal').textContent = Math.round(data.health);
        }
        if (typeof data.armor === 'number'){
          setBar(q('armorFill'), data.armor);
          q('armorVal').textContent = Math.round(data.armor);
        }
        if (typeof data.stamina === 'number'){
          setBar(q('staminaFill'), data.stamina);
          q('staminaVal').textContent = Math.round(data.stamina);
        }
        if (typeof data.oxygen === 'number'){
          setBar(q('oxygenFill'), data.oxygen);
          q('oxygenVal').textContent = Math.round(data.oxygen);
        }
        if (typeof data.money === 'number') q('money').textContent = data.money.toLocaleString('en-US');
        if (typeof data.kills === 'number') q('kills').textContent = data.kills;
        if (typeof data.serverId !== 'undefined') q('serverId').textContent = data.serverId;
      }
    }
  });
})();
