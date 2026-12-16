// @ts-nocheck
/* Name generator, taken from the Dungeon Cartographer (nogal-dev's map app), English version.
   Each people has its own first names or syllables (by gender) and surnames or nicknames.
   Arcanum uses it to name your mage; races may later pick the people. */
const NG_PICK=a=>a[Math.floor(Math.random()*a.length)], NG_CAP=s=>s.charAt(0).toUpperCase()+s.slice(1);
const NG_V=/[aeiouáéíóúyæ]/i;
// joins two pieces without leaving three consonants or two equal vowels in a row
function ngJoin(a,b){ if(!a) return b; if(!b) return a; const la=a.slice(-1), fb=b.charAt(0);
  if(la.toLowerCase()===fb.toLowerCase()&&NG_V.test(la)) return a+b.slice(1);
  if(!NG_V.test(la)&&!NG_V.test(fb)&&!NG_V.test(a.slice(-2,-1)||'a')) return a.slice(0,-1)+b;
  return a+b; }
function ngWord(P,M,E,nMid){ let w=NG_PICK(P); for(let i=0;i<nMid;i++) w=ngJoin(w,NG_PICK(M)); w=ngJoin(w,NG_PICK(E)); return NG_CAP(w); }
// compound surname: noun (· = masculine) + agreeing adjective (root without -o/-a, or invariable if it ends in e/odd consonant)
function ngComp(nouns,adjs){ const n=NG_PICK(nouns.split(' ')), m=n.endsWith('·'), w=m?n.slice(0,-1):n; let a=NG_PICK(adjs.split(' '));
  if(!/(e|z|s|gris)$/.test(a)) a+=m?'o':'a'; if(a==='pequeño'||a==='pequeña'){} return w+(w.slice(-1)===a.charAt(0)?a.slice(1):a); }
const NGE={
  m:['Robert','William','Thomas','John','Henry','Edmund','Walter','Hugh','Roger','Simon','Geoffrey','Richard','Gilbert','Ralph','Alan','Adam','Peter','Stephen','Nicholas','Martin','Oliver','Ned','Tom','Will','Jack','Harry','Bertram','Osric','Wilfred','Godwin','Edwin','Arthur'],
  f:['Alice','Matilda','Emma','Agnes','Margery','Joan','Isabel','Edith','Maud','Beatrice','Cecily','Eleanor','Rose','Mabel','Juliana','Avice','Elena','Sybil','Amice','Lucy','Anne','Mary','Catherine','Helen','Margaret','Clare','Ida','Hilda','Ellen','Rowena'],
  sur:['Smith','Miller','Cooper','Fletcher','Thatcher','Baker','Carter','Turner','Fisher','Hayward','Wright','Brewer','Mason','Taylor','Walker','Ward','Webb','Hill','Brook','Thorne','Ashby','Fairfax','Holt','Marsh','Wood','Shepherd','Tanner','Chandler','Archer','Hunt'],
  plA:['Ash','Oak','Elm','Stone','Mill','Brook','Black','White','Green','Red','Cold','North','South','East','West','Long','High','Fair','Thorn','Wolf','Raven','Hart','Fox','Kings','Bram','Clay','Wind','Salt','Old','New'],
  plB:['ford','ton','bury','wick','ham','field','dale','brook','by','stead','well','moor','cliff','hollow','bridge','worth','combe','gate','vale','haven','ridge','holm','mere','ley'],
  anim:['Boar','Bear','Griffon','Dragon','Raven','Wolf','Stag','Rooster','Bull','Fox','Owl','Ram','Hound','Cat','Horse','Unicorn','Goat','Hare','Mule','Serpent','Goose','Mare','Rat','Mermaid','Manticore','Hen','Trout'],
  adj:['One-Eyed','Drunken','Sleeping','Golden','Laughing','Lame','Fat','Thirsty','Silver','Dancing','Old','Lucky','Red','Black','Wandering','Merry','Grumpy','Smoky'],
  obj:['Barrel','Anvil','Cauldron','Lantern','Horn','Shield','Cask','Chalice','Chest','Oar','Tankard','Sword','Crown','Cup','Horseshoe','Pot','Key','Bell','Pipe'],
  mat:['Copper','Silver','Gold','Iron','Oak','Amber','Bone','Pewter','Bronze','Crystal'],
  nick:['the One-Armed','the Quick','the Fat','the Red','the Deaf','the Old'],
  shipF:['Mermaid','Gull','Breeze','Star','Maiden','Wave','Widow','Storm','Pearl','Swallow','Albatross','Shark','Dolphin','Leviathan','Falcon','Sailor','Corsair','Wanderer'],
  shipA:['Wind','Song','Fury','Pride','Dream','Cry','Lament','Kiss'], shipB:['the North','the Dawn','the Sea','the Abyss','the Sunset','the King','the Kraken','the Lighthouse'],
  trades:['Smiths','Merchants','Thieves','Alchemists','Carpenters','Bakers','Cartographers','Mages','Hunters','Masons','Weavers','Apothecaries','Navigators','Minstrels'],
  // surnames and nicknames of the other cultures
  elfA:['Silver','Dawn','Moon','Star','Mist','Wind','Leaf','Song','Dew','Frost','River','Shadow'], elfB:['leaf','song','breeze','brook','shade','whisper','bough','light','petal','glade'],
  dwA:['Stone','Iron','Anvil','Fire','Copper','Hammer','Forge','Axe','Shield','Rock','Ember','Grey'], dwB:['beard','fist','helm','hammer','forge','arm','shield','foot','brow','heart'],
  hfA:['Bramble','Honey','Mushroom','Wheat','Apple','Acorn','Brook','Hill','Bread','Nut','Green','Berry'], hfB:['bottom','foot','burrow','field','leaf','hill','barrel','wood','top','dale'],
  gnA:['Cog','Spring','Spark','Gear','Bolt','Pinion','Tinker','Fizz','Sprocket','Whirl'], gnB:['wick','whistle','spinner','gadget','bottom','nozzle','sprocket','widget'],
  gnM:['the Absent-Minded','the Inventor','the Curious','Sparky','the Mender','the Jumper'], gnF:['the Absent-Minded','the Inventor','the Curious','Sparky','the Mender','the Jumper'],
  orc:['Skullcrusher','Brokentooth','One-Eye','Ironbiter','Stonefist','Blackblood','Worldsplitter','Cut-Ear','Bonegnawer','Longtusk'],
  tief:['Hope','Sorrow','Ruin','Glory','Grief','Faith','Temperance','Yearning','Fear','Doubt','Silence','Song','Torment','Mercy','Joy','Penance','Patience','Desire','Victory','Nostalgia'],
  gol:['Bearkiller','Farsight','Steadyfoot','Peakclimber','Icebreaker','Thundervoice','Windrunner','Openhand'],
};
function ngPlaceEn(){ let a=NG_PICK(NGE.plA), b=NG_PICK(NGE.plB); if(a.slice(-1)===b.charAt(0)) b=b.slice(1); return a+b; }
const ngPlace=ngPlaceEn;
const NG_CULT={
  castilian:{n:'Humano (castellano)', m:['Rodrigo','Álvaro','Sancho','Gonzalo','Nuño','Fernán','Lope','Diego','Martín','Gil','Ramiro','Íñigo','Pedro','García','Bermudo','Tello','Suero','Mendo','Vela','Fruela','Ordoño','Munio','Pelayo','Alfonso','Garci','Rui','Esteban','Bernardo','Hernando','Lucas'],
    f:['Jimena','Urraca','Elvira','Inés','Mencía','Leonor','Teresa','Berenguela','Sancha','Aldonza','Constanza','Toda','Oria','Marina','Beatriz','Estefanía','Guiomar','Brianda','Juana','Catalina','Violante','Olalla','Lambra','Elo','Aldara','Isabel','Blanca','Sol','María'],
    sur:()=>Math.random()<.55?NG_PICK(['Rodríguez','Álvarez','Sánchez','González','Núñez','Fernández','López','Díaz','Martínez','Gil','Ramírez','Pérez','Garcés','Bermúdez','Téllez','Suárez','Méndez','Velázquez','Ordóñez','Muñoz','Peláez']):'de '+ngPlace() },
  northern:{n:'Humano (norteño)', m:['Bjarn','Thor','Ragn','Eir','Sig','Hal','Gunn','Ulf','Asg','Ing','Tor','Arn','Ketil','Hrafn','Leif','Skeg','Ottar','Vig','Brand','Orm'], mE:['','ar','ulf','mund','rik','geir','vald','ir','i','bjorn'],
    f:['Ast','Sig','Gud','Ran','Hild','Ing','Thor','Frey','Ylv','Sol','Ase','Rag','Eyd','Gunn','Lif','Thyr'], fE:['hild','run','dis','frid','a','veig','ny','borg','gerd','laug'],
    sur:g=>NG_PICK(['Hal','Bjarn','Ulf','Thor','Ketil','Orm','Arn','Leif','Hrafn','Brand'])+(g==='f'?'sdóttir':'sson') },
  southern:{n:'Humano (del sur)', P:['Az','Kar','Mer','Sa','Ra','Ha','Ja','Fa','Na','Ta','Qa','Za','Ba','Sha','Da'], M:['li','ri','mi','ra','di','si','ha'], mE:['im','ad','ir','an','ul','eb','ar','id','un'], fE:['ara','ira','iya','ena','ima','ah','ina','ela','isha'],
    sur:()=>NG_PICK(['ibn ','bin ','al-'])+ngWord(['Ka','Ha','Sa','Ra','Fa','Ja','Ma'],['li','ri','si'],['im','ad','ir','an','ul'],0) },
  elf:{n:'Elfo', P:['Ae','Ai','Cae','El','Ela','Fae','Gal','Ila','Ith','Lae','Lia','Lor','Mae','Mir','Nae','Nim','Rae','Sae','Sil','Tha','Thal','Vae','Val','Yl','Ys','Ero','Iri','Aru','Elu','Lua'], M:['la','li','lo','ra','ri','re','the','tha','va','vi','sa','ne','na','el','ya','lu'],
    mE:['ar','as','orin','il','an','en','eth','indel','anis','ith','ion','ael','iros','elen','orn'], fE:['ira','ielle','wyn','ae','ia','essa','ara','ith','elle','yra','ane','aris','eth','enya','ylle'],
    sur:()=>NG_PICK(['Hoja','Canto','Brisa','Rama','Estrella','Rocío','Luz','Sombra','Flor','Pluma','Fuente','Viento'])+' '+NG_PICK(['de Plata','del Alba','Lunar','Alta','del Ocaso','Clara','de Plata Vieja','del Bosque','Serena','del Río','Errante','de Escarcha']) },
  dwarf:{n:'Enano', P:['Bal','Bor','Brom','Dag','Dor','Dur','Gar','Grun','Hal','Har','Kar','Mor','Nor','Ruk','Tur','Ul','Vund','Brak','Drog','Gund','Thra','Krag','Bof','Durn','Ost','Rag'], M:['ga','ri','du','bo','gri','ra'],
    mE:['in','ar','ek','rik','dun','grim','bur','nar','rak','dal','urn','ok','ain'], fE:['a','ra','dis','hild','ia','ga','vi','run','na','ka','bera','grid'],
    sur:()=>ngComp('Barba Yunque· Hacha Piedra Roca Hierro· Forja Escudo· Martillo· Pico· Brasa Cobre·','gris fuerte hond rojo firme dur negr ardiente larg viej partid anch') },
  halfling:{n:'Mediano', P:['Bar','Bol','Cas','Fil','Lin','Mer','Os','Pez','Rob','Tob','Wal','Nan','Pip','Rol','Tom','Bru','Cal','Lu','Dor','Hob'], M:['i','e','o','ar','ol'],
    mE:['o','ín','ito','olo','ardo','ano','iso','uco'], fE:['a','ita','ina','ela','eta','illa','uca','ia'],
    sur:()=>ngComp('Zarza Miel Seta Trigo· Hoja Mora Arroyo· Colina Manzana Bellota Nuez Hierba Piedra Pan·','verde dulce alt hond buen clar tiern pequeñ redond dorad suave alegre') },
  gnome:{n:'Gnomo', P:['Tib','Pim','Fodd','Nack','Quim','Bix','Lom','Twee','Dil','Rip','Mop','Gub','Fliz','Nob','Zib','Tock','Pud','Wim'], M:['bi','li','ri','ni','do','pi','ki'],
    mE:['ble','wick','ix','ock','ibus','ius','o','enzo','ott'], fE:['ina','ella','ix','ora','ibel','ette','ula','iana'],
    sur:g=>Math.random()<.5?ngComp('Tuerca Chispa Muelle· Rueda Engranaje· Bisagra Piñón· Trompo· Llavín·','fin alegre loc veloz list torcid brillante suelt'):NG_PICK(g==='f'?['la Despistada','la Inventora','la Curiosa','la Chispa','la Remendona','la Saltarina']:['el Despistado','el Inventor','el Curioso','el Chispas','el Remendón','el Saltarín']) },
  orc:{n:'Orco', P:['Gr','Kr','Thr','Uz','Z','Sk','Dr','M','B','Gh','Ur','Gor','Mog','Rok','Vrag','Shak','Nar','Bru'], M:['a','u','o','ag','ug','ok'],
    mE:['ag','uk','ash','osh','urz','gar','nak','rok','zug','ok','ush','gul'], fE:['a','ka','ga','ra','sha','ukha','ogga','asha'],
    sur:()=>NG_PICK(['Rompecráneos','Diente Roto','el Tuerto','Muerdehierro','Puño de Piedra','Sangrenegra','Tajamundos','Oreja Cortada','Gruñehuesos','Colmillo Largo']) },
  tiefling:{n:'Tiefling', P:['Az','Vex','Zar','Ith','Bael','Cyr','Hes','Mal','Sar','Xan','Ezr','Ves','Ery','Vh','Zeph','Ul'], M:['a','e','i','o','me','ra','ri'],
    mE:['ius','eth','iel','oran','ax','emos','ul','yr','oth','azar'], fE:['ira','ys','ael','essa','une','ith','iva','ora','azra'],
    virtue:['Esperanza','Desdicha','Ruina','Gloria','Pena','Fe','Templanza','Ansia','Miedo','Duda','Silencio','Canción','Tormento','Clemencia','Alegría','Penitencia','Paciencia','Deseo','Victoria','Nostalgia'] },
  dragonborn:{n:'Dracónido', P:['Vor','Kesh','Ixa','Zur','Thur','Okr','Seth','Vrak','Xar','Drak','Ush','Hax','Qir','Zor','Kaz','Ruth'], M:['a','e','i','or','ra'],
    mE:['ax','esk','orr','ix','umar','thra','vex','dun','kor','iss'], fE:['ra','thys','ixa','esha','ara','ynn','irra','vexa'],
    sur:()=>'del clan '+ngWord(['Kr','Vh','Th','Zh','Dr','Ks'],['a','e','i'],['eth','orak','ix','ath','unn'],1) },
  goliath:{n:'Goliat', P:['Bru','Tok','Ama','Hud','Kae','Ruo','Sei','Ulo','Voa','Ena','Dha','Oku','Ile','Tue'], M:['ka','ma','la','gu'],
    mE:['thak','ran','lak','nuk','gath','mul','kan','vok'], fE:['thi','la','na','ki','raga','lea','mia'],
    sur:()=>'«'+NG_PICK(['Cazaosos','Mira-Lejos','Pie Firme','Trepacumbres','Rompehielos','Voz de Trueno','Corre-Vientos','Mano Abierta'])+'»' },
  aasimar:{n:'Aasimar', P:['Ae','Ari','Cel','Eli','Lu','Ser','Sol','Ura','Zar','Ama','Ori','Thea','Ves'], M:['a','e','i','ra','le'],
    mE:['adel','iel','enor','ion','aris','ael','oth'], fE:['ana','ora','iel','estra','ina','ara','ielle'] },
};
const ngeCmp=(A,B)=>NG_PICK(A)+NG_PICK(B);
{ const C=NG_CULT;
  Object.assign(C.castilian,{n:'Human (English)',m:NGE.m,f:NGE.f,sur:()=>Math.random()<.7?NG_PICK(NGE.sur):'of '+ngPlace()});
  C.northern.n='Human (Northern)'; C.southern.n='Human (Southern)';
  C.elf.sur=()=>ngeCmp(NGE.elfA,NGE.elfB); C.dwarf.sur=()=>ngeCmp(NGE.dwA,NGE.dwB); C.halfling.sur=()=>ngeCmp(NGE.hfA,NGE.hfB);
  C.gnome.sur=g=>Math.random()<.5?ngeCmp(NGE.gnA,NGE.gnB):NG_PICK(g==='f'?NGE.gnF:NGE.gnM);
  C.orc.sur=()=>NG_PICK(NGE.orc); C.tiefling.virtue=NGE.tief; C.dragonborn.sur=()=>'of clan '+ngWord(['Kr','Vh','Th','Zh','Dr','Ks'],['a','e','i'],['eth','orak','ix','ath','unn'],1);
  C.goliath.sur=()=>'“'+NG_PICK(NGE.gol)+'”';
  /* the invented syllables, without accents (in English «Linoín» looks Spanish) */
  const noAcc=x=>x.normalize('NFD').replace(/[̀-ͯ]/g,'').normalize('NFC');
  for(const c of Object.values(C)) for(const k of ['P','M','mE','fE']) if(Array.isArray(c[k])) c[k]=c[k].map(noAcc); }
function ngPerson(cult,g,full=true){ const C=NG_CULT[cult]||NG_CULT.castilian; if(g!=='m'&&g!=='f') g=Math.random()<.5?'m':'f';
  if(cult==='tiefling'&&Math.random()<.35) return NG_PICK(C.virtue);
  let first; if(C[g]&&!C[g+'E']) first=NG_PICK(C[g]); else if(C[g]&&C[g+'E']) first=NG_CAP(ngJoin(NG_PICK(C[g]),NG_PICK(C[g+'E']))); else first=ngWord(C.P,C.M||[''],C[g+'E'],Math.random()<.45?1:0);
  if(!full||!C.sur) return first; return first+' '+C.sur(g); }
/** The peoples the generator knows, with their display names. */
export const NAME_CULTS = Object.fromEntries(Object.entries(NG_CULT).map(([k, c]) => [k, c.n])) as Record<string, string>;
/** A random name for a mage: a person of the given people (or any), up to 24 letters. */
export function mageName(cult?: string, g?: 'm' | 'f'): string {
  const keys = Object.keys(NG_CULT), c = cult && NG_CULT[cult] ? cult : NG_PICK(keys);
  for (let i = 0; i < 10; i++) { const n = ngPerson(c, g || '', true); if (n.length <= 24) return n; const f = ngPerson(c, g || '', false); if (f.length <= 24) return f; }
  return ngPerson(c, g || '', false).slice(0, 24);
}
