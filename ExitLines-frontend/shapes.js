// Exit Lines — shape library + geometry kit (shared by the game, the gallery and the Flutter export)
// Authoring space: any units, x right, y down. Each shape is auto-fitted to the board.
// Primitives (all plain arrays so they export to JSON):
//   ['c',cx,cy,r]                        circle
//   ['e',cx,cy,rx,ry,deg]                ellipse rotated clockwise by deg
//   ['r',cx,cy,w,h,deg,radius]           rounded rect centred at cx,cy, rotated clockwise
//   ['p',[x1,y1,x2,y2,...]]              polygon
//   ['arc',cx,cy,r1,r2,a0,a1]            ring sector, angles in degrees, 0 = right, 90 = down (r1 0 = pie)
//   ['path','svg path d']                SVG path (fill rule nonzero)
// Shape: {id,en,gu,cat,add:[...],cut:[...],flip,rot,hole,minN}  or a text shape {txt,font}
(function(root){
const C=(x,y,r)=>['c',x,y,r];
const E=(x,y,rx,ry,d=0)=>['e',x,y,rx,ry,d];
const R=(x,y,w,h,d=0,k=0)=>['r',x,y,w,h,d,k];
const P=(...pts)=>['p',pts];
const ARC=(x,y,r1,r2,a0,a1)=>['arc',x,y,r1,r2,a0,a1];
const PATH=d=>['path',d];
// thick line from (x1,y1) to (x2,y2)
const L=(x1,y1,x2,y2,w)=>{const dx=x2-x1,dy=y2-y1,len=Math.hypot(dx,dy);return['r',(x1+x2)/2,(y1+y2)/2,w,len+w,+(Math.atan2(-dx,dy)*180/Math.PI).toFixed(2),w/2]};
const NG=(n,r,rotDeg=0,inner=0)=>{const pts=[],k=inner?n*2:n;for(let i=0;i<k;i++){const a=(rotDeg-90)*Math.PI/180+i*Math.PI*2/k,rr=inner&&i%2?r*inner:r;pts.push(+(Math.cos(a)*rr).toFixed(2),+(Math.sin(a)*rr).toFixed(2))}return['p',pts]};
const legs=(xs,y,w,h)=>xs.map(x=>R(x,y,w,h,0,w/2));
const ring=(n,dist,fn)=>Array.from({length:n},(_,i)=>fn(i*360/n,Math.cos(i*2*Math.PI/n)*dist,Math.sin(i*2*Math.PI/n)*dist));

const S=[];
const add=(cat,id,en,gu,parts,opt={})=>S.push({id,en,gu,cat,add:parts,cut:opt.cut||[],flip:opt.flip!==false,rot:!!opt.rot,hole:!!opt.hole,minN:opt.minN||(cat==='math'?8:20)});

// ---------- Math shapes ----------
add('math','square','Square','ચોરસ',[R(0,0,100,100)],{hole:true});
add('math','rectangle','Rectangle','લંબચોરસ',[R(0,0,170,95)],{rot:true,hole:true});
add('math','circle','Circle','વર્તુળ',[C(0,0,100)],{hole:true});
add('math','oval','Oval','અંડાકાર',[E(0,0,100,64)],{rot:true,hole:true});
add('math','triangle','Triangle','ત્રિકોણ',[NG(3,100)],{rot:true});
add('math','right-triangle','Right triangle','કાટકોણ ત્રિકોણ',[P(-80,80,80,80,-80,-80)],{rot:true});
add('math','isosceles','Tall triangle','સમદ્વિબાજુ ત્રિકોણ',[P(0,-100,58,90,-58,90)],{rot:true});
add('math','pentagon','Pentagon','પંચકોણ',[NG(5,100)],{hole:true});
add('math','hexagon','Hexagon','ષટ્કોણ',[NG(6,100)],{hole:true});
add('math','octagon','Octagon','અષ્ટકોણ',[NG(8,100,22.5)],{hole:true});
add('math','rhombus','Rhombus','સમબાજુ ચતુષ્કોણ',[P(0,-100,62,0,0,100,-62,0)],{rot:true});
add('math','parallelogram','Parallelogram','સમાંતરબાજુ ચતુષ્કોણ',[P(-40,-50,100,-50,40,50,-100,50)],{rot:true});
add('math','trapezium','Trapezium','સમલંબ ચતુષ્કોણ',[P(-45,-50,45,-50,95,50,-95,50)],{rot:true});
add('math','star','Star','તારો',[NG(5,100,0,.45)]);
add('math','star6','Six-point star','છ ખૂણાનો તારો',[NG(6,100,0,.58)],{hole:true});
add('math','semicircle','Semicircle','અર્ધવર્તુળ',[ARC(0,0,0,100,180,360)],{rot:true});
add('math','ring','Ring','વલય',[ARC(0,0,52,100,0,360)]);
add('math','plus','Plus','વત્તા',[R(0,0,62,180),R(0,0,180,62)],{hole:true});
add('math','heart','Heart','દિલ',[PATH('M0,90 C-40,60 -100,20 -100,-30 C-100,-75 -45,-95 0,-50 C45,-95 100,-75 100,-30 C100,20 40,60 0,90 Z')]);
add('math','crescent','Crescent','અર્ધચંદ્ર',[C(0,0,92)],{cut:[C(42,-18,72)]});
add('math','arrow','Arrow','તીર',[P(0,-97,82,-8,36,-8,36,97,-36,97,-36,-8,-82,-8)],{rot:true});
add('math','cross-x','Cross','ગુણાકાર',[L(-80,-80,80,80,50),L(80,-80,-80,80,50)],{hole:true});

// ---------- Animals (side view, facing right) ----------
add('animal','dog','Dog','કૂતરો',[E(-5,0,50,22),C(52,-28,20),E(72,-20,16,10),E(40,-24,8,18,20),E(30,-12,14,20,35),...legs([-45,-25,20,40],34,14,40),E(-58,-18,7,20,-40)]);
add('animal','cat','Cat','બિલાડી',[E(-5,25,35,45),E(15,15,22,35),C(18,-38,24),P(0,-50,4,-82,20,-60),P(18,-60,36,-82,40,-48),E(20,68,16,7),E(-5,66,38,8),E(-48,40,8,30,-25)]);
add('animal','elephant','Elephant','હાથી',[E(0,0,58,40),C(55,-18,30),R(84,22,17,58,-10,8),E(88,52,11,7),E(36,-14,24,34),...legs([-38,-15,20,40],45,22,45),R(-62,14,6,32,20,3)]);
add('animal','horse','Horse','ઘોડો',[E(0,0,52,20),R(40,-28,22,52,30,10),E(62,-55,24,11,35),P(46,-62,50,-82,58,-64),E(34,-36,8,26,30),...legs([-40,-24,24,40],38,13,56),E(-60,16,8,28,25)]);
add('animal','cow','Cow','ગાય',[R(0,0,110,55,0,14),R(68,-20,30,42,0,10),E(72,4,18,12),P(56,-40,50,-60,62,-42),P(80,-40,86,-60,74,-42),E(48,-30,11,5,-20),E(90,-30,11,5,20),E(-5,30,14,8),...legs([-42,-24,22,40],40,15,42),R(-58,10,5,40,10,2),E(-62,32,6,9)]);
add('animal','rabbit','Rabbit','સસલું',[E(0,30,40,32),C(42,-5,22),E(32,-45,8,30,-12),E(50,-44,8,30,12),C(-40,22,12),E(20,60,26,8),E(-15,52,24,14)]);
add('animal','squirrel','Squirrel','ખિસકોલી',[E(10,30,24,32,-10),C(28,-12,17),P(20,-24,24,-42,32,-26),E(-26,6,20,46,12),E(-20,-40,20,18),E(20,60,18,6),E(34,22,6,12,-30)]);
add('animal','giraffe','Giraffe','જિરાફ',[E(0,25,38,20,-8),R(36,-25,16,92,22,8),E(58,-72,18,9,25),E(46,-80,9,4,-20),R(53,-87,5,14),...legs([-28,-14,16,30],62,12,62),R(-38,35,4,30,15,2)]);
add('animal','camel','Camel','ઊંટ',[E(0,0,48,20),C(-18,-16,17),C(16,-16,16),E(50,-14,10,28,35),E(66,-36,17,8,15),...legs([-30,-16,18,32],46,11,52),R(-48,8,4,24,20,2)]);
add('animal','lion','Lion','સિંહ',[R(-22,10,100,30,0,15),E(-56,18,20,22),E(40,-16,30,38),...Array.from({length:12},(_,i)=>C(40+Math.cos(i*Math.PI/6)*30,-16+Math.sin(i*Math.PI/6)*38,11)),E(74,-12,15,14),E(92,-4,13,8),...legs([16,46,-68,-38],46,16,48),E(20,71,12,5),E(50,71,12,5),E(-64,71,12,5),E(-34,71,12,5),L(-74,2,-96,16,6),L(-96,16,-102,-14,6),E(-103,-26,10,13)]);
add('animal','bear','Bear','રીંછ',[E(0,10,52,32),C(-8,-10,26),C(52,-8,22),E(72,0,13,9),C(44,-28,8),...legs([-36,-14,20,40],42,20,30)]);
add('animal','fox','Fox','શિયાળ',[E(-5,8,40,18),P(28,-8,48,-30,80,-4,48,10),P(36,-20,40,-46,52,-26),P(48,-24,58,-46,62,-20),...legs([-30,-16,12,26],30,10,34),E(-62,6,36,14,-20)]);
add('animal','deer','Deer','હરણ',[E(0,0,45,18),R(36,-26,15,42,28,7),E(52,-50,16,9,30),E(40,-58,9,4,-30),L(48,-58,40,-90,6),L(42,-80,28,-92,6),L(46,-72,60,-88,6),...legs([-30,-16,20,32],36,10,50),E(-46,-8,6,8)]);
add('animal','monkey','Monkey','વાંદરો',[C(0,-45,25),C(-27,-45,9),C(27,-45,9),E(0,15,30,40),E(-30,15,8,30,15),E(30,15,8,30,-15),E(-18,56,15,10),E(18,56,15,10),ARC(48,28,20,30,-110,120)]);
add('animal','mouse','Mouse','ઉંદર',[E(0,10,42,26),P(30,-8,78,14,30,30),C(26,-14,14),E(-10,36,10,5),E(25,36,10,5),L(-40,18,-75,-5,5)]);
add('animal','pig','Pig','ભૂંડ',[E(0,0,48,30),C(45,-5,22),R(68,-2,12,20,0,4),P(34,-22,46,-38,52,-18),...legs([-30,-14,16,30],32,13,20),ARC(-52,-8,5,10,90,360)]);
add('animal','turtle','Turtle','કાચબો',[ARC(0,10,0,52,180,360),E(0,10,58,8),C(70,0,13),R(57,6,22,11,0,4),E(-32,20,11,8),E(30,20,11,8),P(-56,8,-74,14,-56,16)]);

// ---------- Birds ----------
add('bird','sparrow','Sparrow','ચકલી',[E(0,10,40,26,-15),C(36,-20,20),P(53,-26,72,-18,53,-11),P(-34,20,-82,42,-78,26,-30,6),R(-2,45,5,22),R(12,45,5,22),R(6,56,28,4,0,2)]);
add('bird','owl','Owl','ઘુવડ',[E(0,10,45,58),P(-40,-36,-34,-74,-14,-46),P(40,-36,34,-74,14,-46),E(-15,68,11,6),E(15,68,11,6)],{cut:[C(-18,-18,13),C(18,-18,13)]});
add('bird','penguin','Penguin','પેંગ્વિન',[E(0,10,36,66),C(0,-52,26),P(20,-56,44,-50,20,-44),E(-36,10,10,32,20),E(36,10,10,32,-20),E(-13,77,15,6),E(13,77,15,6)]);
add('bird','duck','Duck','બતક',[E(-5,20,52,28),P(-50,8,-78,-8,-54,26),C(38,-22,20),E(28,0,14,22),E(62,-18,17,6,-5)]);
add('bird','swan','Swan','હંસ',[E(-10,30,55,26),P(-58,18,-88,-2,-40,8),R(36,-6,13,62,12,6),E(42,-38,15,10,-10),P(54,-42,76,-34,54,-32)]);
add('bird','peacock','Peacock','મોર',[ARC(-30,40,0,92,195,300),E(18,34,24,16,-25),L(28,22,42,-20,15),C(44,-28,14),P(52,-30,64,-26,52,-22),L(44,-38,40,-52,4),L(44,-38,50,-52,4),R(12,60,5,26),R(24,60,5,26)],{cut:[205,225,245,265,285].map(a=>C(-30+Math.cos(a*Math.PI/180)*68,40+Math.sin(a*Math.PI/180)*68,8))});
add('bird','parrot','Parrot','પોપટ',[E(0,0,24,40,15),C(12,-42,18),P(26,-50,42,-38,32,-24,24,-34),P(-10,28,-36,96,-20,98,8,34),R(0,44,96,9,0,4),E(6,38,10,5)]);
add('bird','flamingo','Flamingo','ફ્લેમિંગો',[E(0,-10,36,20,-10),ARC(38,-50,15,24,90,360),E(62,-46,11,8),P(66,-42,72,-26,60,-38),P(-34,-14,-50,-4,-30,0),R(2,48,5,76),L(-6,12,-22,32,5),L(-22,32,-6,40,5),R(10,86,20,5,0,2)]);
add('bird','hen','Hen','મરઘી',[C(0,10,40),P(-30,-10,-56,-48,-62,-10,-40,20),C(32,-30,16),P(22,-42,26,-58,32,-46,36,-60,42,-42),E(44,-14,4,7),P(46,-33,60,-28,46,-23),R(-8,56,5,24),R(10,56,5,24)]);
add('bird','eagle','Eagle','ગરુડ',[E(0,0,16,42),C(0,-44,13),P(-5,-35,5,-35,0,-24),P(-12,-16,-100,-52,-92,-32,-102,-26,-86,-12,-96,0,-70,6,-12,16),P(12,-16,100,-52,92,-32,102,-26,86,-12,96,0,70,6,12,16),P(-12,34,12,34,20,64,-20,64)],{flip:false});

// ---------- Sea and insects ----------
add('sea','fish','Fish','માછલી',[PATH('M-90,0 C-55,-62 25,-62 55,0 C25,62 -55,62 -90,0 Z'),P(40,0,97,-50,97,50)]);
add('sea','whale','Whale','વ્હેલ',[E(0,10,70,36),P(-60,4,-96,-26,-90,10,-96,42),E(12,40,18,6,25),R(40,-38,5,22,0,2),C(33,-55,7),C(47,-55,7)]);
add('sea','dolphin','Dolphin','ડોલ્ફિન',[E(0,0,62,20,-8),E(64,8,20,6,10),P(-6,-16,-16,-46,16,-17),P(-56,4,-88,-18,-76,10,-88,34),E(14,20,15,5,40)]);
add('sea','crab','Crab','કરચલો',[E(0,10,48,30),C(-60,-32,17),C(60,-32,17),L(-38,-6,-54,-26,9),L(38,-6,54,-26,9),...[16,30,44].flatMap(y=>[L(-40,y,-74,y+18,6),L(40,y,74,y+18,6)]),R(-12,-24,5,16,0,2),R(12,-24,5,16,0,2)],{cut:[P(-58,-30,-62,-62,-42,-56),P(58,-30,62,-62,42,-56)],flip:false});
add('sea','octopus','Octopus','ઓક્ટોપસ',[E(0,-25,40,42),...Array.from({length:8},(_,i)=>R(-42+i*12,40,9,52,(i-3.5)*8,4))],{flip:false});
add('sea','butterfly','Butterfly','પતંગિયું',[E(-35,-28,34,30,-20),E(35,-28,34,30,20),E(-28,28,24,22,20),E(28,28,24,22,-20),E(0,0,7,45),L(-3,-44,-16,-66,4),L(3,-44,16,-66,4)],{cut:[C(-40,-30,9),C(40,-30,9)],flip:false});
add('sea','bee','Bee','મધમાખી',[E(0,14,44,28),C(48,8,17),P(-42,10,-64,14,-42,20),E(-12,-36,18,24,-25),E(14,-38,16,22,20),L(54,-8,62,-26,4)],{cut:[R(-14,16,7,50),R(6,16,7,50)]});
add('sea','ladybug','Ladybug','લેડીબગ',[C(0,10,45),E(0,-38,24,15),L(-44,0,-62,-8,5),L(-44,20,-64,26,5),L(44,0,62,-8,5),L(44,20,64,26,5),L(-8,-50,-18,-66,4),L(8,-50,18,-66,4)],{cut:[R(0,20,5,70),C(-20,2,8),C(20,2,8),C(-22,32,7),C(22,32,7)],flip:false});
add('sea','snail','Snail','ગોકળગાય',[C(-5,-10,40),R(8,30,124,18,0,9),E(58,14,12,18,-20),L(58,-4,62,-26,4),L(64,-2,74,-22,4)],{cut:[ARC(-5,-10,14,20,0,290)]});

// ---------- Objects ----------
add('object','trophy','Trophy','ટ્રોફી',[PATH('M-48,-85 H48 V-50 Q48,0 0,5 Q-48,0 -48,-50 Z'),ARC(-48,-55,14,24,90,270),ARC(48,-55,14,24,-90,90),R(0,22,16,36),R(0,50,70,14,0,4),R(0,64,92,14,0,3)],{flip:false});
add('object','anchor','Anchor','લંગર',[ARC(0,-80,10,21,0,360),R(0,0,16,140,0,6),R(0,-45,80,14,0,7),ARC(0,20,58,74,20,160),P(52,22,88,44,58,56),P(-52,22,-88,44,-58,56)],{flip:false});
add('object','key','Key','ચાવી',[ARC(-55,0,14,34,0,360),R(18,0,110,16,0,4),R(52,16,12,22),R(72,16,12,28)]);
add('object','lock','Lock','તાળું',[R(0,25,110,85,0,12),ARC(0,-20,28,44,180,360),R(-36,-12,16,20),R(36,-12,16,20)],{cut:[C(0,14,10),R(0,30,8,24)],flip:false});
add('object','umbrella','Umbrella','છત્રી',[PATH('M-97,5 C-97,-100 97,-100 97,5 Z'),PATH('M-9,0 H9 V68 Q9,97 -22,97 Q-45,97 -45,72 H-28 Q-28,82 -20,82 Q-9,82 -9,68 Z')]);
add('object','cup','Cup','કપ',[PATH('M-80,-70 H45 V40 Q45,85 0,85 H-35 Q-80,85 -80,40 Z'),PATH('M40,-45 H68 Q97,-45 97,-5 Q97,35 68,35 H40 V13 H64 Q76,13 76,-5 Q76,-23 64,-23 H40 Z')]);
add('object','bell','Bell','ઘંટ',[PATH('M0,-92 C48,-92 58,-45 60,0 C62,40 80,55 92,70 H-92 C-80,55 -62,40 -60,0 C-58,-45 -48,-92 0,-92 Z'),PATH('M-22,66 H22 Q22,97 0,97 Q-22,97 -22,66 Z'),C(0,-98,9)],{flip:false});
add('object','clock','Alarm clock','ઘડિયાળ',[ARC(0,0,72,92,0,360),R(0,-28,9,60,0,4),R(20,10,10,46,-63,5),C(0,0,10),C(-58,-78,17),C(58,-78,17),L(-48,80,-62,100,10),L(48,80,62,100,10)],{flip:false});
add('object','scissors','Scissors','કાતર',[ARC(-30,58,12,24,0,360),ARC(30,58,12,24,0,360),R(6,-24,16,136,20,8),R(-6,-24,16,136,-20,8)],{flip:false});
add('object','guitar','Guitar','ગિટાર',[C(0,45,42),C(0,-5,32),R(0,-66,16,92),R(0,-114,28,26,0,5),R(0,62,36,8)],{cut:[C(0,14,13)],flip:false});
add('object','bicycle','Bicycle','સાયકલ',[ARC(-58,30,30,40,0,360),ARC(58,30,30,40,0,360),L(-58,30,-5,30,9),L(-5,30,-22,-22,9),L(-22,-22,-58,30,9),L(-22,-22,36,-26,9),L(-5,30,36,-26,9),L(36,-26,58,30,9),R(-24,-30,28,9,0,4),L(30,-40,50,-42,8)]);
add('object','car','Car','ગાડી',[R(0,10,200,46,0,16),P(-56,-12,-36,-52,34,-52,62,-12),C(-55,35,25),C(55,35,25)],{cut:[P(-44,-17,-30,-43,-5,-43,-5,-17),P(5,-17,5,-43,28,-43,46,-17),C(-55,35,9),C(55,35,9)]});
add('object','plane','Aeroplane','વિમાન',[E(0,0,16,96),P(-12,-16,-100,16,-100,32,-12,16),P(12,-16,100,16,100,32,12,16),P(-8,64,-42,84,-42,95,-8,86),P(8,64,42,84,42,95,8,86)],{flip:false});
add('object','house','House','ઘર',[P(-82,-2,0,-86,82,-2),R(0,46,130,100),R(46,-48,18,42)],{cut:[R(0,72,28,50),R(-36,30,26,26),R(36,30,26,26)]});
add('object','crown','Crown','મુગટ',[P(-92,72,-92,-55,-46,5,0,-85,46,5,92,-55,92,72),C(-92,-62,10),C(0,-92,10),C(92,-62,10)],{flip:false});
add('object','rocket','Rocket','રોકેટ',[PATH('M0,-97 C42,-60 42,0 32,40 L65,82 L25,70 L20,88 H-20 L-25,70 L-65,82 L-32,40 C-42,0 -42,-60 0,-97 Z')],{cut:[C(0,-30,14)],flip:false});
add('object','gem','Diamond gem','હીરો',[P(-95,-30,-52,-82,52,-82,95,-30,0,92)],{flip:false});
add('object','shield','Shield','ઢાલ',[PATH('M-82,-88 H82 V0 Q82,62 0,97 Q-82,62 -82,0 Z')],{flip:false});
add('object','bulb','Light bulb','બલ્બ',[C(0,-25,55),P(-30,12,30,12,22,40,-22,40),R(0,54,42,28,0,5)],{cut:[R(0,50,46,4),R(0,60,46,4)],flip:false});
add('object','boat','Sailboat','હોડી',[P(-82,42,82,42,62,72,-62,72),R(0,-10,6,104),P(7,-66,7,34,72,34),P(-7,-48,-7,34,-62,34),P(3,-64,3,-80,24,-72)]);
add('object','teapot','Teapot','કીટલી',[E(0,15,55,42),E(0,-26,30,10),C(0,-38,9),P(44,8,90,-26,96,-18,56,36),ARC(-55,12,17,29,90,270),R(0,55,62,8,0,3)]);
add('object','hourglass','Hourglass','રેતઘડી',[P(-60,-86,60,-86,9,0,60,86,-60,86,-9,0),R(0,-92,140,14,0,4),R(0,92,140,14,0,4)],{flip:false});

// ---------- Nature and food ----------
add('nature','tree','Tree','વૃક્ષ',[C(0,-38,50),C(-40,-8,36),C(40,-8,36),R(0,62,24,70,0,4)]);
add('nature','pine','Pine tree','દેવદાર',[P(0,-100,40,-50,20,-50,58,0,30,0,72,50,-72,50,-30,0,-58,0,-20,-50,-40,-50),R(0,70,22,42)],{flip:false});
add('nature','leaf','Leaf','પાંદડું',[E(10,-10,38,82,40),L(-50,62,-28,38,8)]);
add('nature','flower','Flower','ફૂલ',[...ring(5,46,(a,x,y)=>E(x,y-30,26,32,a-90)),C(0,-30,26),R(0,70,10,80,0,5),E(20,80,22,9,-30)],{cut:[C(0,-30,10)]});
add('nature','sun','Sun','સૂરજ',[C(0,0,46),...ring(8,74,(a,x,y)=>R(x,y,16,30,a-90,6))],{flip:false});
add('nature','cloud','Cloud','વાદળ',[C(-45,12,40),C(0,-12,52),C(48,8,40),R(0,32,170,40,0,20)]);
add('nature','mountain','Mountains','પર્વત',[P(-100,70,-38,-52,0,0,30,-72,100,70)]);
add('nature','mushroom','Mushroom','મશરૂમ',[PATH('M-100,2 C-104,-118 104,-118 100,2 C64,-16 -64,-16 -100,2 Z'),PATH('M-22,-14 L22,-14 C23,30 30,64 62,94 Q0,106 -62,94 C-30,64 -23,30 -22,-14 Z')],{cut:[C(-50,-36,15),C(6,-66,15),C(54,-34,13)]});
add('nature','drop','Water drop','ટીપું',[C(0,30,62),P(0,-96,-57,6,57,6)],{flip:false});
add('nature','apple','Apple','સફરજન',[C(-30,12,56),C(30,12,56),L(4,-44,12,-74,8),E(34,-70,18,9,-25)]);
add('nature','mango','Mango','કેરી',[E(0,6,52,66,25),C(-14,-30,34),L(-20,-62,-24,-80,6),E(4,-80,22,8,-15)]);
add('nature','banana','Banana','કેળું',[C(0,-40,90),R(-86,-38,14,24,-30,4)],{cut:[C(0,-85,92)]});
add('nature','cherry','Cherries','ચેરી',[C(-30,45,26),C(32,40,26),L(-30,20,8,-62,6),L(32,15,8,-62,6),E(30,-64,24,10,-20)]);
add('nature','strawberry','Strawberry','સ્ટ્રોબેરી',[C(-25,-8,40),C(25,-8,40),P(-62,-2,62,-2,0,86),P(-42,-44,-22,-62,0,-48,22,-62,42,-44,0,-34)]);
add('nature','carrot','Carrot','ગાજર',[P(-38,-46,38,-46,0,94),E(0,-46,38,10),E(-16,-74,9,26,-22),E(0,-80,9,28),E(16,-74,9,26,22)],{flip:false});
add('nature','icecream','Ice cream','આઈસ્ક્રીમ',[P(-50,8,50,8,0,98),C(0,-24,52),C(0,-78,38),C(0,-120,10)],{flip:false});
add('nature','cactus','Cactus','થોર',[R(0,0,36,170,0,18),R(-34,-4,34,14,0,7),R(-48,-28,14,50,0,7),R(34,16,34,14,0,7),R(48,-6,14,50,0,7),P(-40,80,40,80,30,112,-30,112)]);

// ---------- Festival and India ----------
add('festival','diya','Diya','દીવો',[ARC(0,0,0,70,0,180),E(0,0,72,10),E(0,72,26,6),C(0,-36,15),P(-15,-38,15,-38,0,-86)],{flip:false});
add('festival','kite','Kite','પતંગ',[P(0,-95,72,0,0,70,-72,0),P(0,60,-14,96,14,96),E(-18,92,10,5,30),E(18,92,10,5,-30)],{flip:false});
add('festival','kalash','Kalash','કળશ',[C(0,30,52),R(0,-22,40,22,0,6),E(0,-36,42,9),E(0,-62,24,30),E(-34,-48,26,9,-25),E(34,-48,26,9,25),R(0,82,50,12,0,4)],{flip:false});
add('festival','temple','Temple','મંદિર',[R(0,72,172,28,0,2),R(0,30,122,60),P(-52,2,52,2,30,-74,0,-96,-30,-74),L(0,-96,0,-126,4),P(2,-126,32,-117,2,-107)],{cut:[ARC(0,52,0,20,180,360),R(0,62,40,20)],flip:false});
add('festival','rangoli','Rangoli','રંગોળી',[...ring(8,48,(a,x,y)=>E(x,y,16,34,a-90)),C(0,0,26),...ring(8,84,(a)=>C(Math.cos((a+22.5)*Math.PI/180)*84,Math.sin((a+22.5)*Math.PI/180)*84,10))],{cut:[C(0,0,11),...ring(8,54,(a,x,y)=>E(x,y,5,13,a-90))],flip:false});
add('festival','lotus','Lotus','કમળ',[E(0,-22,17,56),E(-30,-10,16,52,-28),E(30,-10,16,52,28),E(-56,10,14,44,-56),E(56,10,14,44,56),E(0,36,72,14)],{flip:false});
add('festival','dhol','Dhol','ઢોલ',[R(0,0,140,90,0,10),E(-70,0,16,48),E(70,0,16,48),L(-20,-46,-30,-90,6),L(20,-46,30,-90,6),L(-30,-90,30,-90,6)],{cut:[L(-48,-38,-24,38,4),L(-24,38,0,-38,4),L(0,-38,24,38,4),L(24,38,48,-38,4)]});

// ---------- Gujarati letters and digits ----------
const GU_FONT='"Noto Sans Gujarati"';
const guV=[['અ','a'],['આ','aa'],['ઇ','i'],['ઈ','ii'],['ઉ','u'],['ઊ','uu'],['ઋ','ru'],['એ','e'],['ઐ','ai'],['ઓ','o'],['ઔ','au'],['અં','am'],['અઃ','ah']];
const guC=[['ક','ka'],['ખ','kha'],['ગ','ga'],['ઘ','gha'],['ઙ','nga'],['ચ','cha'],['છ','chha'],['જ','ja'],['ઝ','jha'],['ઞ','nya'],['ટ','Ta'],['ઠ','Tha'],['ડ','Da'],['ઢ','Dha'],['ણ','Na'],['ત','ta'],['થ','tha'],['દ','da'],['ધ','dha'],['ન','na'],['પ','pa'],['ફ','pha'],['બ','ba'],['ભ','bha'],['મ','ma'],['ય','ya'],['ર','ra'],['લ','la'],['વ','va'],['શ','sha'],['ષ','Sha'],['સ','sa'],['હ','ha'],['ળ','La'],['ક્ષ','ksha'],['જ્ઞ','gna']];
const guD='૦૧૨૩૪૫૬૭૮૯';
for(const [g,t] of guV)S.push({id:'gu-'+t,en:'Gujarati vowel '+t,gu:g,cat:'gujarati',txt:g,font:GU_FONT,flip:false,rot:false,hole:false,minN:22});
for(const [g,t] of guC)S.push({id:'gu-'+t,en:'Gujarati letter '+t,gu:g,cat:'gujarati',txt:g,font:GU_FONT,flip:false,rot:false,hole:false,minN:22});
[...guD].forEach((g,i)=>S.push({id:'gu-num'+i,en:'Gujarati number '+i,gu:g,cat:'gujarati',txt:g,font:GU_FONT,flip:false,rot:false,hole:false,minN:20}));

// ---------- English letters and numbers ----------
const EN_FONT='"Noto Sans"';
for(const ch of 'ABCDEFGHKLMNOPRSTUVWXYZ')S.push({id:'en-'+ch,en:'Letter '+ch,gu:ch,cat:'english',txt:ch,font:EN_FONT,flip:false,rot:false,hole:false,minN:20});
for(const ch of '23456789')S.push({id:'en-num'+ch,en:'Number '+ch,gu:ch,cat:'english',txt:ch,font:EN_FONT,flip:false,rot:false,hole:false,minN:20});

const CATS={math:['Shapes','આકાર'],animal:['Animals','પ્રાણીઓ'],bird:['Birds','પક્ષીઓ'],sea:['Sea & insects','દરિયો અને જીવજંતુ'],object:['Objects','વસ્તુઓ'],nature:['Nature & food','કુદરત અને ખોરાક'],festival:['Festival & India','તહેવાર અને ભારત'],gujarati:['Gujarati letters','ગુજરાતી અક્ષરો'],english:['English letters','અંગ્રેજી અક્ષરો']};

// ---------- geometry (browser only) ----------
const D2R=Math.PI/180;
function inPoly(pts,x,y){let c=false;for(let i=0,j=pts.length-2;i<pts.length;j=i,i+=2){const xi=pts[i],yi=pts[i+1],xj=pts[j],yj=pts[j+1];if(((yi>y)!==(yj>y))&&(x<(xj-xi)*(y-yi)/(yj-yi)+xi))c=!c}return c}
let pctx=null;const pcache={};
function prim(q){
  const t=q[0];
  if(t==='c')return(x,y)=>Math.hypot(x-q[1],y-q[2])<q[3];
  if(t==='e'){const co=Math.cos(q[5]*D2R),si=Math.sin(q[5]*D2R);return(x,y)=>{const dx=x-q[1],dy=y-q[2],u=dx*co+dy*si,v=-dx*si+dy*co;return(u/q[3])**2+(v/q[4])**2<1}}
  if(t==='r'){const co=Math.cos(q[5]*D2R),si=Math.sin(q[5]*D2R),hw=q[3]/2,hh=q[4]/2,k=Math.min(q[6]||0,hw,hh);
    return(x,y)=>{const dx=x-q[1],dy=y-q[2],u=Math.abs(dx*co+dy*si),v=Math.abs(-dx*si+dy*co);if(u>hw||v>hh)return false;if(k&&u>hw-k&&v>hh-k)return Math.hypot(u-(hw-k),v-(hh-k))<k;return true}}
  if(t==='p')return(x,y)=>inPoly(q[1],x,y);
  if(t==='arc')return(x,y)=>{const dx=x-q[1],dy=y-q[2],d=Math.hypot(dx,dy);if(d<q[3]||d>q[4])return false;if(q[6]-q[5]>=360)return true;let a=Math.atan2(dy,dx)/D2R;while(a<q[5])a+=360;while(a>=q[5]+360)a-=360;return a<=q[6]};
  if(t==='path'){pctx=pctx||document.createElement('canvas').getContext('2d');const p=pcache[q[1]]||(pcache[q[1]]=new Path2D(q[1]));return(x,y)=>pctx.isPointInPath(p,x,y)}
  return()=>false;
}
const testerCache={};
// returns f(u,v) with u,v in [-1,1] -> inside?
function tester(s){
  if(testerCache[s.id])return testerCache[s.id];
  let f;
  if(s.txt){
    const Rz=320,c=document.createElement('canvas');c.width=c.height=Rz;const g=c.getContext('2d');
    g.font='900 '+Math.round(Rz*.62)+'px '+s.font+',sans-serif';g.textAlign='center';g.textBaseline='middle';g.fillText(s.txt,Rz/2,Rz/2);
    const d=g.getImageData(0,0,Rz,Rz).data,on=(x,y)=>d[(y*Rz+x)*4+3]>110;
    let x0=Rz,y0=Rz,x1=0,y1=0;for(let y=0;y<Rz;y++)for(let x=0;x<Rz;x++)if(on(x,y)){if(x<x0)x0=x;if(x>x1)x1=x;if(y<y0)y0=y;if(y>y1)y1=y}
    const cx=(x0+x1)/2,cy=(y0+y1)/2,h=Math.max(x1-x0,y1-y0)/2*1.04;
    f=(u,v)=>{const x=Math.round(cx+u*h),y=Math.round(cy+v*h);return x>=0&&y>=0&&x<Rz&&y<Rz&&on(x,y)};
  }else{
    const A=s.add.map(prim),K=s.cut.map(prim),raw=(x,y)=>A.some(t=>t(x,y))&&!K.some(t=>t(x,y));
    let x0=1e9,y0=1e9,x1=-1e9,y1=-1e9;
    for(let y=-220;y<=220;y+=2.5)for(let x=-220;x<=220;x+=2.5)if(raw(x,y)){if(x<x0)x0=x;if(x>x1)x1=x;if(y<y0)y0=y;if(y>y1)y1=y}
    const cx=(x0+x1)/2,cy=(y0+y1)/2,h=Math.max(x1-x0,y1-y0)/2*1.03;
    f=(u,v)=>raw(cx+u*h,cy+v*h);
  }
  return testerCache[s.id]=f;
}
// board mask N×N with optional twist {flip,rot,hole}
function mask(s,N,tw={}){
  const f=tester(s),m=new Array(N*N);
  for(let y=0;y<N;y++)for(let x=0;x<N;x++){
    let u=(x+.5)/N*2-1,v=(y+.5)/N*2-1;
    if(tw.flip)u=-u;
    for(let i=0;i<(tw.rot||0);i++)[u,v]=[v,-u];
    m[y*N+x]=f(u,v)&&!(tw.hole&&Math.hypot(u,v)<.26);
  }
  return m;
}
const fontsReady=()=>(typeof document!=='undefined'&&document.fonts)?Promise.all([document.fonts.load('900 64px "Noto Sans Gujarati"','કખગ'),document.fonts.load('900 64px "Noto Sans"','AB')]).catch(()=>{}):Promise.resolve();
root.ShapeKit={shapes:S,cats:CATS,tester,mask,fontsReady};
})(typeof window!=='undefined'?window:globalThis);
