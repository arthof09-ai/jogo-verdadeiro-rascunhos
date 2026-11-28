/* ORDEM CORRECÇÃO DA ENTRADA (achado do ensaio de 27/11/2026) — a porta do jogo verdadeiro na web.
 *
 * Porquê HTML: no ensaio, a caixa desenhada pelo Godot dentro do <canvas> não pegava no celular (o export não tem
 * <input> nenhum: o Godot usa uma div.ime invisível re-focada por temporizador e o texto do teclado do celular não
 * chega) e nascia minúscula (escala contada em px de aparelho com DPR 3). O protótipo do Mestre (jogo-t1, REF_133) faz
 * a entrada em HTML por cima do jogo, com <input> nativos — esta porta segue essa construção e esse aspecto.
 *
 * Quem decide é o Godot: este ficheiro só desenha e passa o que se escreve. O lobby (cenas/lobby/lobby.gd), quando vê
 * window.EntradaHTML, esconde a caixa dele, regista as funções (campos, entrar, mestre, modo, sair) e manda o estado
 * (EntradaHTML.estado(json)): a validação dos campos (rede/validar_entrada.gd), as frases do servidor e a ligação
 * continuam num só sítio. Enquanto o motor ainda carrega, a porta já está no ecrã e um «Entrar» fica em espera
 * («A preparar a mesa…») até o lobby se registar.
 *
 * O autoload EntradaWeb esconde a porta quando a cena deixa de ser o lobby (arena, ecrã do Mestre) e o lobby mostra-a
 * de novo quando volta (token perdido, outro aparelho, «Sair desta mesa»). */
(function () {
  'use strict';
  var BASE = 'entrada/';
  var fila = [];          // pedidos feitos antes de o lobby se registar
  var funcs = {};         // as funções registadas pelo lobby
  var ultimo = null;      // o último estado mandado pelo lobby
  var vista = 'botoes';   // botoes | mestre | jogadora | espera
  var tocou = { nome: false, senha: false, pin: false };
  var raiz, fora, erroEntrada, btnMestre, btnJogadora, pnMestre, pnJogadora, pnEspera;
  var campoNome, campoSenha, campoPin, erroJog, erroMes, textoEspera, btnSair, video;

  function el(tag, classe, texto) {
    var e = document.createElement(tag);
    if (classe) e.className = classe;
    if (texto != null) e.textContent = texto;
    return e;
  }
  function cabecalho(titulo, aoFechar) {
    var c = el('div', 'ent-cabecalho compacto');
    c.appendChild(el('h2', null, titulo));
    if (aoFechar) {
      var x = el('button', 'ent-fechar', '✕');
      x.type = 'button'; x.setAttribute('aria-label', 'Fechar');
      x.addEventListener('click', aoFechar);
      c.appendChild(x);
    }
    return c;
  }
  function campo(id, rotulo, tipo, extra) {
    var l = el('label', 'cl', rotulo); l.htmlFor = id;
    var i = el('input', 'ent-campo'); i.id = id; i.type = tipo;
    i.setAttribute('autocomplete', 'off'); i.setAttribute('autocorrect', 'off'); i.spellcheck = false;
    Object.keys(extra || {}).forEach(function (k) { i.setAttribute(k, extra[k]); });
    return [l, i];
  }

  function montar() {
    fora = el('div'); fora.id = 'entrada-fora';
    raiz = el('div'); raiz.id = 'entrada';
    raiz.setAttribute('role', 'dialog'); raiz.setAttribute('aria-label', 'Entrada da mesa');

    video = el('video', 'ent-video'); video.id = 'ent-video-loop';
    video.muted = true; video.loop = true; video.autoplay = true; video.preload = 'auto';
    video.setAttribute('playsinline', ''); video.setAttribute('muted', '');
    video.poster = BASE + 'loop-quadro0.webp'; video.src = BASE + 'video-loop.mp4';
    video.addEventListener('error', function () { video.style.display = 'none'; }); // fica a arte parada (poster/fundo)
    raiz.appendChild(video);
    raiz.appendChild(el('h1', 'ent-placa', 'Assimilação'));

    erroEntrada = el('p', 'ent-erro-entrada'); erroEntrada.setAttribute('role', 'alert');
    raiz.appendChild(erroEntrada);
    btnMestre = el('button', 'ent-btn'); btnMestre.id = 'ent-mestre'; btnMestre.type = 'button';
    btnMestre.appendChild(el('span', null, 'Entrar como Mestre'));
    btnJogadora = el('button', 'ent-btn'); btnJogadora.id = 'ent-jogadora'; btnJogadora.type = 'button';
    btnJogadora.appendChild(el('span', null, 'Entrar como Jogadora'));
    raiz.appendChild(btnMestre); raiz.appendChild(btnJogadora);

    // Mestre: o PIN (o servidor exige 6 dígitos ou mais e trava as tentativas).
    pnMestre = el('form', 'ent-painel'); pnMestre.id = 'ent-painel-mestre'; pnMestre.hidden = true;
    pnMestre.setAttribute('novalidate', '');
    pnMestre.appendChild(cabecalho('Entrar como Mestre', function () { mostrarVista('botoes'); }));
    var cp = campo('ent-pin', 'PIN do Mestre', 'password', { inputmode: 'numeric', enterkeyhint: 'go', placeholder: 'PIN' });
    campoPin = cp[1]; pnMestre.appendChild(cp[0]); pnMestre.appendChild(campoPin);
    erroMes = el('p', 'ent-erro'); erroMes.setAttribute('role', 'alert'); pnMestre.appendChild(erroMes);
    var bm = el('button', 'ent-accao', 'Entrar'); bm.id = 'ent-entrar-mestre'; bm.type = 'submit';
    pnMestre.appendChild(bm);
    raiz.appendChild(pnMestre);

    // Jogadora: o nome da personagem e a senha simples.
    pnJogadora = el('form', 'ent-painel'); pnJogadora.id = 'ent-painel-jogadora'; pnJogadora.hidden = true;
    pnJogadora.setAttribute('novalidate', '');
    pnJogadora.appendChild(cabecalho('Entrar como Jogadora', function () { mostrarVista('botoes'); }));
    var cn = campo('ent-nome', 'Nome da personagem', 'text', { autocapitalize: 'words', enterkeyhint: 'next', placeholder: 'Nome da personagem' });
    var cs = campo('ent-senha', 'Senha', 'password', { enterkeyhint: 'go', placeholder: 'Senha' });
    campoNome = cn[1]; campoSenha = cs[1];
    pnJogadora.appendChild(cn[0]); pnJogadora.appendChild(campoNome);
    pnJogadora.appendChild(cs[0]); pnJogadora.appendChild(campoSenha);
    erroJog = el('p', 'ent-erro'); erroJog.setAttribute('role', 'alert'); pnJogadora.appendChild(erroJog);
    var bj = el('button', 'ent-accao', 'Entrar'); bj.id = 'ent-entrar-jogadora'; bj.type = 'submit';
    pnJogadora.appendChild(bj);
    raiz.appendChild(pnJogadora);

    // Já na mesa (ou a ligar): a frase do lobby e «Sair desta mesa».
    pnEspera = el('div', 'ent-painel'); pnEspera.id = 'ent-painel-espera'; pnEspera.hidden = true;
    pnEspera.appendChild(cabecalho('A mesa', null));
    textoEspera = el('p', 'ent-texto'); textoEspera.setAttribute('role', 'status'); pnEspera.appendChild(textoEspera);
    btnSair = el('button', 'ent-ligacao', 'Sair desta mesa'); btnSair.type = 'button'; btnSair.id = 'ent-sair';
    pnEspera.appendChild(btnSair);
    raiz.appendChild(pnEspera);

    document.body.appendChild(fora);
    document.body.appendChild(raiz);
    document.documentElement.classList.add('entrada-visivel');

    btnMestre.addEventListener('click', function () { mostrarVista('mestre', true); });
    btnJogadora.addEventListener('click', function () { mostrarVista('jogadora', true); });
    campoNome.addEventListener('keydown', function (e) {
      if (e.key === 'Enter') { e.preventDefault(); campoSenha.focus(); }
    });
    [['nome', campoNome], ['senha', campoSenha], ['pin', campoPin]].forEach(function (par) {
      par[1].addEventListener('input', function () { tocou[par[0]] = true; mandarCampos(); });
      par[1].addEventListener('focus', function () {
        setTimeout(function () { try { par[1].scrollIntoView({ block: 'nearest' }); } catch (_) {} }, 60);
      });
    });
    pnJogadora.addEventListener('submit', function (e) {
      e.preventDefault();
      tocou.nome = tocou.senha = true;
      pedir('entrar', [campoNome.value, campoSenha.value, '']);
    });
    pnMestre.addEventListener('submit', function (e) {
      e.preventDefault();
      tocou.pin = true;
      pedir('mestre', ['', '', campoPin.value]);
    });
    btnSair.addEventListener('click', function () { pedir('sair', []); });

    // O teclado do celular encolhe a área visível: o painel sobe e cabe (protótipo, SENTENCA 2.6).
    if (window.visualViewport) {
      var aoVV = function () {
        var vv = window.visualViewport;
        var baixo = vv.height < 320;
        raiz.classList.toggle('teclado', baixo);
        [pnMestre, pnJogadora, pnEspera].forEach(function (pn) { pn.style.maxHeight = baixo ? (vv.height - 16) + 'px' : ''; });
        var a = document.activeElement;
        if (a && a.classList && a.classList.contains('ent-campo')) { try { a.scrollIntoView({ block: 'nearest' }); } catch (_) {} }
      };
      window.visualViewport.addEventListener('resize', aoVV);
    }
    mostrarVista('botoes');
  }

  function mostrarVista(v, focar, doLobby) {
    vista = v;
    btnMestre.hidden = btnJogadora.hidden = v !== 'botoes';
    erroEntrada.hidden = v !== 'botoes';
    pnMestre.hidden = v !== 'mestre';
    pnJogadora.hidden = v !== 'jogadora';
    pnEspera.hidden = v !== 'espera';
    if (v === 'botoes') { erroJog.textContent = ''; erroMes.textContent = ''; }
    if (!doLobby && (v === 'mestre' || v === 'jogadora')) chamar('modo', [v === 'mestre']);
    // Focar dentro do toque: é o que deixa o celular abrir o teclado (como o «Entrar com a senha» do protótipo).
    if (focar && v === 'mestre') campoPin.focus();
    if (focar && v === 'jogadora') (campoNome.value ? campoSenha : campoNome).focus();
    pintarErros();
  }

  function chamar(nome, args) {
    var f = funcs[nome];
    if (typeof f !== 'function') return false;
    try { f.apply(null, args); } catch (e) { console.error('entrada: ' + nome + ' falhou: ' + e); }
    return true;
  }
  function mandarCampos() { chamar('campos', [campoNome.value, campoSenha.value, campoPin.value]); }

  // Um pedido do utilizador: vai já ao lobby, ou espera por ele (o motor ainda a carregar).
  function pedir(acao, valores) {
    if (acao === 'entrar' || acao === 'mestre') {
      if (!funcs.campos) {
        fila = [[acao, valores]];
        avisar('A preparar a mesa…', true);
        console.log('entrada: ' + acao + ' em espera (o jogo ainda carrega)');
        return;
      }
      chamar('campos', valores); // o lobby valida e responde já (estado), antes de esta linha acabar
      var d = (ultimo && ultimo.dicas) || {};
      var fora = acao === 'mestre' ? d.pin : (d.nome || d.senha);
      if (fora) { pintarErros(); return; } // campo fora: nada sai do aparelho e o que se escreveu fica
      chamar(acao, []);
      // o PIN e a senha nunca ficam na tela (como o lobby fazia)
      if (acao === 'mestre') campoPin.value = '';
      if (acao === 'entrar') campoSenha.value = '';
      return;
    }
    chamar(acao, valores);
  }

  function avisar(texto, neutro) {
    var alvo = vista === 'mestre' ? erroMes : vista === 'jogadora' ? erroJog : erroEntrada;
    alvo.textContent = texto || '';
    alvo.classList.toggle('neutro', !!neutro);
  }

  // As dicas da validação (do lobby) só aparecem depois de se escrever no campo; o aviso do servidor manda mais.
  function pintarErros() {
    if (!ultimo) return;
    var d = ultimo.dicas || {};
    if (vista === 'jogadora') {
      var dica = (tocou.nome && d.nome) || (tocou.senha && d.senha) || '';
      avisar(ultimo.aviso || dica, false);
    } else if (vista === 'mestre') {
      avisar(ultimo.aviso || (tocou.pin && d.pin) || '', false);
    } else if (vista === 'botoes') {
      avisar(ultimo.aviso || '', false);
    }
  }

  var api = {
    versao: 1,
    // O lobby regista as funções dele (JavaScriptBridge.create_callback). Com a última, despeja a fila.
    registar: function (nome, f) {
      funcs[nome] = f;
      if (nome === 'campos') { console.log('entrada: lobby ligado'); mandarCampos(); }
      if (funcs.campos && funcs.entrar && funcs.mestre && fila.length) {
        var p = fila.shift(); fila = [];
        pedir(p[0], p[1]);
      }
    },
    // O estado do lobby (JSON): vista formulario|ligando|na_mesa, texto, aviso, modo_mestre, dicas, papel.
    estado: function (json) {
      try { ultimo = JSON.parse(json); } catch (_) { return; }
      if (ultimo.vista === 'ligando' || ultimo.vista === 'na_mesa') {
        // o Mestre passa logo ao ecrã dele: a frase da jogadora («Esperando o Mestre…») não é para ele
        textoEspera.textContent = (ultimo.vista === 'na_mesa' && ultimo.papel === 'mestre') ? 'A abrir a mesa do Mestre…' : (ultimo.texto || '');
        btnSair.hidden = !(ultimo.vista === 'na_mesa' && ultimo.papel === 'jogadora');
        if (vista !== 'espera') mostrarVista('espera', false, true);
        console.log('entrada: ' + ultimo.vista + ' — ' + (ultimo.texto || ''));
        return;
      }
      // formulario
      if (vista === 'espera') mostrarVista(ultimo.modo_mestre ? 'mestre' : (campoNome.value ? 'jogadora' : 'botoes'), false, true);
      else if (ultimo.modo_mestre && vista === 'botoes' && ultimo.aviso) mostrarVista('mestre', false, true);
      pintarErros();
    },
    // O autoload EntradaWeb: true = a porta à vista; false = o jogo (arena, ecrã do Mestre) recebe o toque.
    mostrar: function (sim) {
      document.documentElement.classList.toggle('entrada-visivel', !!sim);
      if (video) { try { if (sim) { var p = video.play(); if (p && p.catch) p.catch(function () {}); } else video.pause(); } catch (_) {} }
      if (!sim) {
        if (document.activeElement && document.activeElement.blur) document.activeElement.blur();
        // o teclado do PC volta ao jogo (o export já não foca o canvas ao arrancar: a porta é que tinha o foco)
        var cv = document.getElementById('canvas');
        if (cv) { try { cv.focus(); } catch (_) {} }
      }
      console.log('entrada: ' + (sim ? 'à vista' : 'escondida'));
    },
    vista: function () { return vista; },
  };
  window.EntradaHTML = api;

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', montar);
  else montar();
})();
