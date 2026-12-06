// Usage: node window-replay.mjs sweep.json early-links.json
// Run from the Rule 110 repository root after replaying both inputs.
// Both finders rebuild their finite tables and independently check every local transition.
import { readFileSync } from "node:fs";

const temporalPlans = [
  [["0","00","00000001"],68,300,550,17289],
  [["0000000001","","0"],68,300,550,10596],
  [["00000001","","000"],68,300,550,6615],
  [["00000001","0","01"],68,300,550,6711],
  [["0000000100","","1"],68,300,550,20546],
  [["00000001","","010"],68,300,550,7167],
  [["0000000101","","0"],68,300,550,26370],
  [["0000001","","0000"],68,300,550,5184],
  [["0000001","","0001"],68,300,550,2151],
  [["0000001","0","001"],68,300,550,8429],
  [["0000001","000","1"],68,300,550,8429],
  [["0000001","","0010"],68,300,550,40531],
  [["0000001","0","010"],68,300,550,8429],
  [["0000001","00","10"],68,300,550,8429],
  [["0000001","","0011"],68,300,550,2319],
  [["0000001","","0100"],68,300,550,41979],
  [["00000010","10","1"],68,300,550,13921],
  [["0000001010","","1"],68,300,550,10596],
  [["0000001","","0110"],68,300,550,40581],
  [["0000001","","0111"],68,300,550,40823],
  [["0000001011","","1"],68,300,550,20405],
  [["0000001","","1000"],68,300,550,2715],
  [["0000001","","1001"],68,300,550,40631],
  [["0000001100","","1"],68,300,550,20425],
  [["0000001","","1100"],68,300,550,40819],
  [["0000001110","","1"],68,300,550,10596],
  [["0000010","","0001"],68,300,550,40967],
  [["0000010","00","01"],68,300,550,8429],
  [["00000100","0","01"],68,300,550,6765],
  [["0000010","","0111"],68,300,550,41363],
  [["0000010011","","1"],68,300,550,20642],
  [["0000010100","","1"],68,300,550,15538],
  [["0000010","","1011"],68,300,550,41635],
  [["0000010111","","1"],68,300,550,24474],
  [["0000011","","0001"],68,300,550,2217],
  [["00000110","10","1"],68,300,550,7059],
  [["0000011100","","1"],68,300,550,20417],
  [["0000100","","0001"],68,300,550,2223],
  [["0000100","","0011"],68,300,550,2273],
  [["0000100","","0111"],68,300,550,2239],
  [["0000100","10","01"],68,300,550,9272],
  [["00001001","","010"],68,300,550,7383],
  [["00001001","0","10"],68,300,550,7251],
  [["0000100","","1101"],68,300,550,2375],
  [["00001001","10","1"],68,300,550,7083],
  [["0000100111","","0"],68,300,550,11372],
  [["0000100111","","1"],68,300,550,20317],
  [["0000101","","0001"],68,300,550,40711],
  [["00001","01","0010"],68,300,550,19235],
  [["0000101","","0100"],68,300,550,40567],
  [["0000101","","0110"],68,300,550,2328],
  [["0000101","","0111"],68,300,550,3007],
  [["0000101","","1000"],68,300,550,2487],
  [["0000101","","1100"],68,300,550,3244],
  [["0000101110","","1"],68,300,550,24474],
  [["0000101","","1110"],68,300,550,2279],
  [["0","00","01011111"],68,300,550,24399],
  [["0000101111","","1"],68,300,550,101457],
  [["0000110","","0001"],68,300,550,2051],
  [["0000110011","","1"],68,300,550,99048],
  [["0000111","","0010"],68,300,550,3201],
  [["0000111011","","1"],68,300,550,21110],
  [["0000111","","1000"],68,300,550,40531],
  [["0000111","","1001"],68,300,550,41311],
  [["0001","0","000001"],68,300,550,7812],
  [["0001000000","","1"],68,300,550,12500],
  [["0001","0","000011"],68,300,550,7812],
  [["0001","0","000100"],68,300,550,6976],
  [["00010000","10","1"],68,300,550,14992],
  [["0001000100","","1"],68,300,550,98831],
  [["0001","","0001010"],68,300,550,13488],
  [["0001","000","1011"],68,300,550,2092],
  [["0001000","","1011"],68,300,550,40499],
  [["0001","","0010000"],68,300,550,13424],
  [["0001","0","010000"],68,300,550,7812],
  [["0001001","","0010"],68,300,550,40945],
  [["0001","","0010011"],68,300,550,13581],
  [["0001","0","010011"],68,300,550,7136],
  [["0001001","","0011"],68,300,550,40681],
  [["0001","","0010100"],68,300,550,13790],
  [["0001","0","010100"],68,300,550,2148],
  [["00010010","10","1"],68,300,550,7539],
  [["0001","0","010111"],68,300,550,7816],
  [["0001001","","0111"],68,300,550,2659],
  [["0001001","","1000"],68,300,550,2263],
  [["0001001100","","1"],68,300,550,15538],
  [["0001001","","1100"],68,300,550,2384],
  [["00010011","10","1"],68,300,550,7335],
  [["0001","","0011110"],68,300,550,13382],
  [["00010011","","110"],68,300,550,6999],
  [["0001","","0100000"],68,300,550,17728],
  [["0001","0","100000"],68,300,550,10008],
  [["0001010000","","1"],68,300,550,21467],
  [["0001","0","100101"],68,300,550,2092],
  [["0001","0","100111"],68,300,550,7812],
  [["00010","","100111"],68,300,550,19203],
  [["0001","","0101001"],68,300,550,13530],
  [["0001","0","101001"],68,300,550,8238],
  [["0001010","","1011"],68,300,550,40661],
  [["0001","","0101111"],68,300,550,13850],
  [["0001","0","101111"],68,300,550,8238],
  [["0001010111","","1"],68,300,550,20670],
  [["0001","","0110000"],68,300,550,13488],
  [["0001","0","110000"],68,300,550,7812],
  [["0001","0","110001"],68,300,550,7816],
  [["0001011","","0010"],68,300,550,2875],
  [["0001011","","0100"],68,300,550,41615],
  [["0001","0","110101"],68,300,550,7416],
  [["00010110","10","1"],68,300,550,7041],
  [["0001","0","111000"],68,300,550,2164],
  [["0001","0","111001"],68,300,550,7812],
  [["0001011","100","1"],68,300,550,8529],
  [["0001","0","111011"],68,300,550,2180],
  [["0001","","0111100"],68,300,550,13384],
  [["0001011","","1100"],68,300,550,41425],
  [["0001","0","111101"],68,300,550,7812],
  [["0001011","","1101"],68,300,550,2951],
  [["0001","011","1110"],68,300,550,2180],
  [["0001100000","","1"],68,300,550,25855],
  [["0001","","1000011"],68,300,550,13382],
  [["0001","1","000100"],68,300,550,7144],
  [["00011000","10","1"],68,300,550,7305],
  [["0001100010","","1"],68,300,550,10596],
  [["0001","","1001000"],68,300,550,15735],
  [["0001","10010","01"],68,300,550,882],
  [["0001100100","","1"],68,300,550,15512],
  [["0001100101","","0"],68,300,550,12092],
  [["0001","","1001011"],68,300,550,13488],
  [["0001","1","001011"],68,300,550,7876],
  [["0001100","","1011"],68,300,550,40617],
  [["0001","1","001100"],68,300,550,7908],
  [["0001","","1010000"],68,300,550,14320],
  [["0001","1","010000"],68,300,550,7896],
  [["0001","1","010001"],68,300,550,9926],
  [["0001101","","1000"],68,300,550,45297],
  [["0001","","1011100"],68,300,550,15251],
  [["0001","1","011100"],68,300,550,7876],
  [["0001110010","","1"],68,300,550,11352],
  [["0001110","","1011"],68,300,550,2207],
  [["0001111","","0010"],68,300,550,2255],
  [["0010000","","0001"],68,300,550,40691],
  [["00100001","","010"],68,300,550,6807],
  [["0010000","","1011"],68,300,550,41343],
  [["0","010001","0010"],68,300,550,12607],
  [["0010001","","0110"],68,300,550,41311],
  [["0010001","","0111"],68,300,550,46065],
  [["0010001","","1110"],68,300,550,41039],
  [["00100100","10","1"],68,300,550,6819],
  [["0010010","","0111"],68,300,550,40549],
  [["0010010011","","1"],68,300,550,11304],
  [["0010010","10","01"],68,300,550,8479],
  [["0010010","100","1"],68,300,550,8529],
  [["0010010","","1011"],68,300,550,40963],
  [["0010","0","110011"],68,300,550,7080],
  [["0010011","","0110"],68,300,550,2875],
  [["0010011","100","1"],68,300,550,8479],
  [["0010011","","1100"],68,300,550,40743],
  [["0010011","","1101"],68,300,550,41583],
  [["0010011","","1110"],68,300,550,40499],
  [["0010100","","0001"],68,300,550,41039],
  [["0010","1","000010"],68,300,550,7472],
  [["0010","1","001000"],68,300,550,7816],
  [["0010","100","1101"],68,300,550,2164],
  [["0010","","1001111"],68,300,550,11814],
  [["001","0101","0100"],68,300,550,14459],
  [["0010","1","010100"],68,300,550,7360],
  [["0010101","","0100"],68,300,550,41427],
  [["0010101011","","1"],68,300,550,21227],
  [["0010101","","1000"],68,300,550,40591],
  [["0010101100","","1"],68,300,550,20243],
  [["0010","1","011100"],68,300,550,8302],
  [["00101011","10","1"],68,300,550,13422],
  [["0010","","1100001"],68,300,550,14674],
  [["0010110","0","001"],68,300,550,8479],
  [["0010","","1100111"],68,300,550,24652],
  [["00101","","100111"],68,300,550,12575],
  [["0010","","1101001"],68,300,550,13650],
  [["0010","","1110001"],68,300,550,965],
  [["0010111000","","1"],68,300,550,24474],
  [["0010","1","110100"],68,300,550,2196],
  [["0010","","1110101"],68,300,550,1001],
  [["0010111","","0110"],68,300,550,2455],
  [["0010111","","1000"],68,300,550,40661],
  [["001","0111","1001"],68,300,550,13691],
  [["0010111","","1001"],68,300,550,40591],
  [["0010","1","111100"],68,300,550,8096],
  [["0010111","","1100"],68,300,550,2783],
  [["0011001","","0100"],68,300,550,44217],
  [["0011001010","","1"],68,300,550,11404],
  [["0011001011","","1"],68,300,550,98876],
  [["001","","10100000"],68,300,550,44449],
  [["0011011100","","1"],68,300,550,20972],
  [["0011011","1","100"],68,300,550,8429],
  [["0011","1","000100"],68,300,550,7892],
  [["00111000","10","1"],68,300,550,7152],
  [["0011","1","001010"],68,300,550,7206],
  [["0011100","","1011"],68,300,550,3248],
  [["0011","","1010000"],68,300,550,21248],
  [["0011","","1010100"],68,300,550,14174],
  [["0011101","","1000"],68,300,550,2216],
  [["0011110000","","1"],68,300,550,15538],
  [["001","","11100010"],68,300,550,33254],
  [["0011","1","100010"],68,300,550,7080],
  [["00111100","10","1"],68,300,550,12017],
  [["01000000","00","1"],68,300,550,7371],
  [["0100000","","0011"],68,300,550,40873],
  [["0100000","","1011"],68,300,550,2101],
  [["0100000110","","1"],68,300,550,18448],
  [["0100001","","0010"],68,300,550,40611],
  [["0100001","","1000"],68,300,550,2553],
  [["0100001","","1100"],68,300,550,2335],
  [["0100010010","","1"],68,300,550,15512],
  [["0100010","","1101"],68,300,550,3244],
  [["0100011","","1100"],68,300,550,40667],
  [["01001000","0","01"],68,300,550,6903],
  [["0100100","","0011"],68,300,550,2875],
  [["0100100100","","1"],68,300,550,11220],
  [["0100100","","1011"],68,300,550,2907],
  [["01001","","001100"],150,350,730,50364],
  [["0100100","","1101"],68,300,550,40741],
  [["01001010","10","1"],68,300,550,7017],
  [["0100101","","1000"],68,300,550,43696],
  [["0100","1","011100"],68,300,550,7880],
  [["0100","1","110100"],68,300,550,7140],
  [["01001","","110100"],150,350,730,50380],
  [["0100111","","1001"],68,300,550,40649],
  [["0100111100","","1"],68,300,550,24474],
  [["0100111","","1100"],68,300,550,40499],
  [["0","","1001111111"],68,300,550,38982],
  [["0101000","","0001"],68,300,550,2568],
  [["0101000","000","1"],68,300,550,32910],
  [["0101000010","","1"],68,300,550,20695],
  [["01010001","00","1"],68,300,550,7221],
  [["0101000","","1101"],68,300,550,43907],
  [["0101000110","","1"],68,300,550,10596],
  [["0101001001","","0"],68,300,550,24474],
  [["01010010","10","1"],68,300,550,16198],
  [["010","","10100011"],68,300,550,28222],
  [["0101010011","","1"],68,300,550,20962],
  [["0101010","100","1"],68,300,550,6110],
  [["0101010100","","1"],68,300,550,10596],
  [["0101011000","","1"],68,300,550,10596],
  [["01010110","10","1"],68,300,550,6873],
  [["0","","1010111001"],68,300,550,37782],
  [["0101011100","","1"],68,300,550,10596],
  [["0101100","","0001"],68,300,550,2087],
  [["010","","11000101"],68,300,550,58061],
  [["010","1100","1011"],68,300,550,21793],
  [["0101100","","1011"],68,300,550,40817],
  [["01011100","00","1"],68,300,550,6795],
  [["0101110001","","0"],68,300,550,20618],
  [["0101110","","1011"],68,300,550,2289],
  [["0101110","","1101"],68,300,550,40631],
  [["010","11","110010"],68,300,550,13715],
  [["0101111","","1001"],68,300,550,41313],
  [["0101111","","1100"],68,300,550,40499],
  [["0110000","","1011"],68,300,550,41405],
  [["01100010","10","1"],68,300,550,6753],
  [["0110010010","","1"],68,300,550,16434],
  [["0110010","","1011"],68,300,550,40567],
  [["0111100","","1011"],68,300,550,2877],
  [["0111111100","","1"],68,300,550,18548],
  [["1000000","","0011"],68,300,550,2272],
  [["10000010","0","01"],68,300,550,15208],
  [["1000010","","0001"],68,300,550,40531],
  [["1000","","0100111"],68,300,550,1001],
  [["1000010","","0111"],68,300,550,41343],
  [["10000101","00","1"],68,300,550,7194],
  [["1000011","","0010"],68,300,550,40661],
  [["1000011","","0100"],68,300,550,40691],
  [["1000100","","0111"],68,300,550,2271],
  [["1000101011","","0"],68,300,550,16482],
  [["10001011","00","1"],68,300,550,14362],
  [["100010110","0","1"],68,300,550,71950],
  [["1000110","","0001"],68,300,550,41667],
  [["100011100","","01"],68,300,550,51233],
  [["100","01","111000"],68,300,550,12631],
  [["10010000","0","01"],68,300,550,7671],
  [["1001000","","0011"],68,300,550,45634],
  [["1001000","","0111"],68,300,550,40599],
  [["100100011","0","1"],68,300,550,81170],
  [["1001","0","001111"],68,300,550,7156],
  [["10010010","0","01"],68,300,550,15837],
  [["1","001010","0001"],68,300,550,13174],
  [["1","001","0100010"],68,300,550,20351],
  [["1","0010","100111"],68,300,550,14427],
  [["10","010","110011"],150,350,730,49286],
  [["1001011","","0100"],68,300,550,43241],
  [["1","0010","111101"],68,300,550,13659],
  [["100111000","0","1"],68,300,550,67328],
  [["1010000","","0001"],68,300,550,41431],
  [["1010000","","0011"],68,300,550,40691],
  [["1010000","","0111"],68,300,550,41079],
  [["101000010","0","1"],68,300,550,66300],
  [["10100011","00","1"],68,300,550,6837],
  [["1010010","","0001"],68,300,550,2329],
  [["101001000","0","1"],68,300,550,24876],
  [["1010011","","0010"],68,300,550,40567],
  [["1010011","","0100"],68,300,550,43773],
  [["1010100","","0001"],68,300,550,2305],
  [["10101000","","001"],68,300,550,7503],
  [["10101011","00","1"],68,300,550,7305],
  [["1011000","","0001"],68,300,550,41515],
  [["1011","","0001000"],68,300,550,13424],
  [["1011","0","010001"],68,300,550,7816],
  [["10110010","00","1"],68,300,550,15892],
  [["1011","","0100010"],68,300,550,13384],
  [["1011","","0100100"],68,300,550,14126],
  [["1011011","","0010"],68,300,550,40499],
  [["1011011","","0100"],68,300,550,4937],
  [["1100010","","0001"],68,300,550,41297],
  [["1100100","","0001"],68,300,550,41023],
  [["11010011","00","1"],68,300,550,6849],
  [["110101011","0","1"],68,300,550,51095],
  [["11100010","00","1"],68,300,550,15878],
  [["1110010","","0001"],68,300,550,2876],
  [["111001010","0","1"],68,300,550,66891],
  [["1110011","","0010"],68,300,550,2547],
  [["1111011","","0010"],68,300,550,40617],
  [["1111011","","0100"],68,300,550,40591]
];
const spatialPlans = [
  [["0001","000","0001"],55,12,2,500,700,6420],
  [["0001","000","0011"],55,12,2,500,700,6420],
  [["0001","000","0100"],55,12,2,500,700,5860],
  [["0001","001","0100"],55,12,2,500,700,6420],
  [["0001","001","0111"],55,12,2,500,700,6432],
  [["0001","001","1100"],55,12,2,500,700,5868],
  [["0001","001","1110"],82,24,4,700,1000,23420],
  [["0001","010","0001"],55,12,2,500,700,6244],
  [["0001","010","0100"],55,12,2,500,700,6420],
  [["0001","010","0111"],55,12,2,500,700,6420],
  [["0001","010","1001"],82,24,4,700,1000,19512],
  [["0001","010","1101"],55,12,2,500,700,6188],
  [["0001","011","0100"],55,12,2,500,700,6620],
  [["0001","100","0011"],55,12,2,500,700,6500],
  [["0001","100","0111"],55,12,2,500,700,5908],
  [["0001","100","1101"],55,12,2,500,700,6508],
  [["0010","000","1011"],55,12,2,500,700,6432],
  [["0010","100","1011"],55,12,2,500,700,6420],
  [["0","","0101110001"],82,24,4,700,1000,115494],
  [["0010","111","1110"],55,12,2,500,700,6420],
  [["0011","011","0100"],55,12,2,500,700,5992],
  [["0011","100","0001"],55,12,2,500,700,6420],
  [["0011","101","0100"],55,12,2,500,700,6780],
  [["0011","110","0100"],55,12,2,500,700,5876],
  [["0011","111","0100"],55,12,2,500,700,6020],
  [["0100","001","1100"],55,12,2,500,700,5828],
  [["0100","111","1100"],55,12,2,500,700,6432],
  [["0110","101","1110"],55,12,2,500,700,5992]
];
const lateLinks = [
  [["0000001110","","1"],264,["0000001010","","1"],231,0,false],
  [["0001100010","","1"],106,["0000000001","","0"],131,1,false],
  [["0001","","1011100"],196,["0001","","0100000"],254,-16,false],
  [["0011011","1","100"],147,["0000001","0","010"],151,3,false],
  [["0101000110","","1"],85,["0000000001","","0"],140,1,false],
  [["0101001001","","0"],121,["0100111100","","1"],107,-1,false],
  [["0101010100","","1"],175,["0000000001","","0"],176,1,false],
  [["0101011000","","1"],191,["0000000001","","0"],252,1,false],
  [["1000","","0100111"],79,["0010","","1110101"],159,-26,false]
];
const lateRepeats = [
  [["0001","000","1011"],144,["0001","000","1011"],141,2],
  [["0001","0","010100"],147,["0001","0","010100"],144,2],
  [["0001","0","100101"],144,["0001","0","100101"],141,2],
  [["0001","0","111000"],144,["0001","0","111000"],141,2],
  [["0001","0","111011"],144,["0001","0","111011"],141,2],
  [["0001","011","1110"],144,["0001","011","1110"],141,2],
  [["0001","10010","01"],113,["0001","10010","01"],111,0],
  [["0010","100","1101"],144,["0010","100","1101"],141,2],
  [["0010","","1110001"],138,["0010","","1110001"],126,4],
  [["0010","1","110100"],144,["0010","1","110100"],141,2],
  [["0010","","1110101"],233,["0010","","1110101"],221,4]
];

const checkTemporal = (() => {
const H = "01101001101000", P = 12; let K;
const TABLE = "01110110";
const mod = (x, p) => (x % p + p) % p;
function visit(machine, last, callback) {
  const [l,c,r] = machine;
  const edge = 2 * last + (K + 12);
  let row = Uint8Array.from({length: 2 * edge + c.length}, (_, i) => {
    const x = i - edge;
    return Number(x < 0 ? l[mod(x,l.length)] : x < c.length ? c[x] : r[mod(x-c.length,r.length)]);
  });
  for (let t = 0; t <= last; t++) {
    // At time t the tails agree with their spatially periodic evolutions
    // outside [-t, c.length+t). Keep K+10 extra cells on each side.
    const lo = edge - 2*t - (K + 12);
    const hi = edge + c.length + (K + 12);
    callback(t, row.subarray(lo,hi).join(""));
    if (t === last) break;
    const next = new Uint8Array(row.length - 2);
    for (let i = 0; i < next.length; i++) {
      next[i] = Number(TABLE[4*row[i] + 2*row[i+1] + row[i+2]]);
    }
    row = next;
  }
}
function eachFactor(row, callback) {
  for (let i = 0; i + K <= row.length; i++) callback(row.slice(i,i+K));
}
function verifyRepresentative(machine, first, last, width) { K=width;
  const sets = Array.from({length:P}, () => new Set());
  const jobs = [];
  function add(t, word) {
    if (word.includes(H)) throw Error("unsafe factor");
    const phase = t % P;
    if (!sets[phase].has(word)) {
      sets[phase].add(word);
      jobs.push([phase,word]); if(jobs.length>100000) throw Error("table cap");
    }
  }
  visit(machine,last,(t,row) => {
    if (t <= first && row.includes(H)) throw Error('representative prefix halt');
    if (t >= first) eachFactor(row,word => add(t,word));
  });
  const initial = jobs.length;
  const mask = (1n << BigInt(K)) - 1n;
  function extend(t,input) {
    for (let i = 0; i < 3; i++)
      if (!sets[t].has(input.slice(i,i+K))) return;
    const c = BigInt("0b" + input), b = c >> 1n, a = c >> 2n;
    add(t+1, (((b|c)&~(a&b&c))&mask).toString(2).padStart(K,"0"));
  }
  for (let i = 0; i < jobs.length; i++) {
    const [t,w] = jobs[i];
    for (const a of ["0","1"]) for (const b of ["0","1"]) {
      extend(t,w+a+b);
      extend(t,a+w+b);
      extend(t,a+b+w);
    }
  }
  // Independent closure audit. Enumerate each valid K+2 input by its
  // leading factor and update the window with the truth table.
  let checked=0;
  for(let t=0;t<P;t++) for(const w of sets[t]) {
    if (w.includes(H)) throw Error("unsafe audit word");
    for(const a of ["0","1"]) for(const b of ["0","1"]) {
      const input=w+a+b;
      if(!sets[t].has(input.slice(1,1+K)) || !sets[t].has(input.slice(2))) continue;
      let output="";
      for(let j=0;j<K;j++) output+=TABLE[4*Number(input[j])+2*Number(input[j+1])+Number(input[j+2])];
      if(!sets[(t+1)%P].has(output)) throw Error("closure audit failed");
      checked++;
    }
  }
  return {machine, words: jobs.length, checked};
}


return verifyRepresentative;
})();
const checkSpatial = (() => {

const H = "01101001101000";
const TABLE = "01110110";

function congruent(value, modulus) {
  return ((value % modulus) + modulus) % modulus;
}

function sample(machine, stop, width, visit) {
  const [left, center, right] = machine;
  const margin = width + 150;
  const edge = 2 * stop + margin;
  let length = 2 * edge + center.length;
  const start = Array.from({length}, (_, index) => {
    const x = index - edge;
    if (x < 0) return left[congruent(x, left.length)];
    if (x < center.length) return center[x];
    return right[(x - center.length) % right.length];
  }).join("");
  let value = BigInt("0b" + start);
  let mask = (1n << BigInt(length)) - 1n;
  for (let t = 0; t <= stop; t++) {
    const row = value.toString(2).padStart(length, "0");
    visit(t, -t - margin, row.slice(edge - 2 * t - margin, edge + center.length + margin));
    const a = value >> 2n;
    const b = value >> 1n;
    mask >>= 2n;
    length -= 2;
    value = ((b | value) & ~(a & b & value)) & mask;
  }
}

function verifySpatial(machine, width, temporal, spatial, first, last) {
  const combinations = Array.from({length: temporal * spatial}, () => new Set());
  const jobs = [];
  const mask = (1n << BigInt(width)) - 1n;
  const digits = ["0", "1"];
  const index = (time, pos) => congruent(time, temporal) * spatial + congruent(pos, spatial);
  function add(time, pos, factor) {
    if (factor.includes(H)) throw Error("unsafe closure");
    const id = index(time, pos);
    if (combinations[id].has(factor)) return;
    if (jobs.length >= 150000) throw Error("table cap");
    combinations[id].add(factor);
    jobs.push([id, factor]);
  }
  sample(machine, last, width, (t, x, row) => {
    if (row.includes(H)) throw Error("halt in finite prefix");
    if (t < first) return;
    for (let i = 0; i + width <= row.length; i++) {
      add(t, x + i, row.slice(i, i + width));
    }
  });
  const initial = jobs.length;
  function allPresent(time, pos, input) {
    for (let i = 0; i < 3; i++) {
      if (!combinations[index(time, pos + i)].has(input.slice(i, i + width))) return false;
    }
    return true;
  }
  function extend(time, pos, input) {
    if (!allPresent(time, pos, input)) return;
    const c = BigInt("0b" + input);
    const a = c >> 2n;
    const b = c >> 1n;
    const output = (((b | c) & ~(a & b & c)) & mask).toString(2).padStart(width, "0");
    add(time + 1, pos + 1, output);
  }
  for (const [id, factor] of jobs) {
    const time = Math.floor(id / spatial);
    const pos = id % spatial;
    for (const a of digits) for (const b of digits) {
      extend(time, pos, factor + a + b);
      extend(time, pos - 1, a + factor + b);
      extend(time, pos - 2, a + b + factor);
    }
  }
  let checked = 0;
  for (const [id, factor] of jobs) {
    const time = Math.floor(id / spatial);
    const pos = id % spatial;
    if (factor.includes(H)) throw Error("unsafe audited factor");
    for (const a of digits) for (const b of digits) {
      const input = factor + a + b;
      if (!allPresent(time, pos, input)) continue;
      let output = "";
      for (let i = 0; i < width; i++) {
        const rule = 4 * Number(input[i]) + 2 * Number(input[i + 1]) + Number(input[i + 2]);
        output += TABLE[rule];
      }
      if (!combinations[index(time + 1, pos + 1)].has(output)) throw Error("closure audit failed");
      checked++;
    }
  }
  return {machine, width, first, last, temporal, spatial, terms: jobs.length, initial, checked};
}

return verifySpatial;
})();

const checkLate = (() => {

const H="01101001101000",T="01110110";
function rowAt([l,c,r],last){
 let edge=2*last+275;
 let row=Uint8Array.from({length:2*edge+c.length},(_,i)=>{
 const x=i-edge;return +(x<0?l[(x%l.length+l.length)%l.length]:x<c.length?c[x]:r[(x-c.length)%r.length]);
 });
 for(let t=0;t<=last;t++){
 const s=row.join("");
 if(s.includes(H))throw Error("unexpected earlier halt");
 if(t===last)return [t-edge,s];
 const next=new Uint8Array(row.length-2);
 for(let i=0;i<next.length;i++)next[i]=+T[4*row[i]+2*row[i+1]+row[i+2]];
 row=next;
 }
}
function gcd(a,b){while(b)[a,b]=[b,a%b];return a;}
function common(a,b){return a*b/gcd(a,b);}
function verifyEq(m,t,n,u){
 const [aLo,aRow]=rowAt(m,t),[bLo,bRow]=rowAt(n,u);
 const leftPeriod=common(m[0].length,n[0].length),rightPeriod=common(m[2].length,n[2].length);
 for(let dx=-255;dx<=255;dx++){
 const lo=Math.max(aLo,bLo+dx),hi=Math.min(aLo+aRow.length,bLo+bRow.length+dx);
 if(Math.min(-t,dx-u)-lo<leftPeriod||hi-Math.max(m[1].length+t,n[1].length+u+dx)<rightPeriod)continue;
 if(aRow.slice(lo-aLo,hi-aLo)===bRow.slice(lo-bLo-dx,hi-bLo-dx))return dx;
 }
 throw Error("cannot check equality");
}

return verifyEq;
})();


const key = machine => machine.join("|");
function coverage(sweep, early, late, accepted) {
 const components = new Map(sweep.pending.map(machine=>[key(machine),key(machine)]));
 components.set("size10","size10");
 const rootKey = name => {
   let root = name;
   while (components.get(root) !== root) {
     if (!components.has(root)) throw Error("link target absent from sweep");
     root = components.get(root);
   }
   return root;
 };
 for (const [m,,n,,,old] of [...early.links, ...late.links]) {
   const a = rootKey(key(m));
   const b = rootKey(old ? "size10" : key(n));
   if (a !== b) components.set(a,b);
 }
 const certified = new Set([rootKey("size10")]);
 for(const [m] of [...early.repeats, ...late.repeats])certified.add(rootKey(key(m)));
 for(const m of accepted)certified.add(rootKey(key(m)));
 const openGroups = new Map();
 let unresolvedDescriptions = 0;
 let remainingSweepRepresentatives = 0;
 for(const [i,m] of sweep.pending.entries()) {
   const group = rootKey(key(m));
   if (certified.has(group)) continue;
   const count = sweep.pendingMultiplicity[i];
   unresolvedDescriptions += count;
   remainingSweepRepresentatives++;
   openGroups.set(group,(openGroups.get(group)??0)+count);
 }
 return {unresolvedDescriptions,remainingSweepRepresentatives,groups:[...openGroups.entries()]};
}

// Each growing-word proof checks the recurrence for every repetition
// count. The traveling pieces are replayed with the cell-wise rule.

const pumpTruth="01110110";
const pumpHalt="01101001101000";
function rot(word,i){
  const n=word.length;
  const offset=((i%n)+n)%n;
  return word.slice(offset)+word.slice(0,offset);
}
function smallest(word){
  for(let n=1;n<=word.length;n++){
    if(word.length%n===0&&word.slice(0,n).repeat(word.length/n)===word) return word.slice(0,n);
  }
}
function evolve(word){
  let next="";
  for(let i=0;i<word.length-2;i++){
    next+=pumpTruth[4*Number(word[i])+2*Number(word[i+1])+Number(word[i+2])];
  }
  return next;
}
function periodic(word){
  return evolve(word.at(-1)+word+word[0]);
}
function familyStep([l,u,v,w,r]){
  if(!u||!w||u.at(-1)!==v.at(-1)||w[0]!==v[0])return null;
  let ll=rot(smallest(periodic(l)),-1);
  let rr=rot(smallest(periodic(r)),1);
  const old=rot(l,-2).repeat(2).slice(0,2)+u+w+r.repeat(2).slice(0,2);
  const raw=evolve(old);
  const a=raw.slice(0,u.length+1),b=raw.slice(u.length+1);
  let i=0,j=0;
  while(i<a.length&&a[i]===ll[i%ll.length])i++;
  while(j<b.length&&b[b.length-j-1]===rr[((-j-1)%rr.length+rr.length)%rr.length])j++;
  if(i===a.length||j===b.length)return null;
  return [rot(ll,i),a.slice(i),periodic(v),b.slice(0,b.length-j),rot(rr,-j)];
}
function familySafe([l,u,v,w,r]){
  for(let k=0;k<Math.ceil(13/v.length)+2;k++){
    const row=l.repeat(2+Math.floor(14/l.length))+u+v.repeat(k)+w+r.repeat(2+Math.floor(14/r.length));
    if(row.includes(pumpHalt))return false;
  }
  return true;
}
function pumpCert(p,period){
  let s=p;
  if(!familySafe(s))return false;
  for(let j=0;j<period;j++){
    s=familyStep(s);
    if(!s||!familySafe(s))return false;
  }
  const [l,u,v,w,r]=p,[ll,uu,vv,ww,rr]=s,base=u+v+w;
  if(l!==ll||r!==rr||uu+ww!==base||v.length!==vv.length)return false;
  let a=uu.length,x=vv,b=u.length,y=v;
  if(a>b)[a,x,b,y]=[b,y,a,x];
  const middle=base.slice(a,b);
  return x+middle===middle+y;
}

const verifyTravelingPieces = (() => {

const TABLE="01110110";
function mod(x,n){return ((x%n)+n)%n;}
function update(row){
 let next="";
 for(let i=0;i<row.length-2;i++){
   next+=TABLE[4*Number(row[i])+2*Number(row[i+1])+Number(row[i+2])];
 }
 return next;
}
function periodic(w){return update(w.at(-1)+w+w[0]);}
function gcd(a,b){while(b)[a,b]=[b,a%b];return a;}
function lcm(a,b){return a*b/gcd(a,b);}
function analyze(piece){
 const {m,lo,t,d}=piece,[l,c,r]=m;
 let left=l,right=r,rowLo=lo-2*t-170;
 let row=Array.from({length:4*t+340+c.length},(_,i)=>{
   const x=rowLo+i-lo;
   return x<0?l[mod(x,l.length)]:x<c.length?c[x]:r[mod(x-c.length,r.length)];
 }).join("");
 const start=row;
 const origin=rowLo;
 const steps=[];
 for(let step=0;step<=t;step++){
   if(row.includes("01101001101000"))throw Error("piece halt");
   let first=0,last=row.length-1;
   while(first<row.length&&row[first]===left[mod(rowLo+first-lo,l.length)])first++;
   while(last>=0&&row[last]===right[mod(rowLo+last-lo-c.length,r.length)])last--;
   if(rowLo+first<-step+lo||rowLo+last>=lo+c.length+step)throw Error("finite cone bound");
   steps.push([rowLo+first,rowLo+last+1]);
   if(step===t)break;
   row=update(row);rowLo++;left=periodic(left);right=periodic(right);
 }
 const from=Math.max(rowLo,origin+d),to=Math.min(rowLo+row.length,origin+start.length+d);
 if(Math.min(lo-t,lo+d)-from<l.length||to-Math.max(lo+c.length+t,lo+c.length+d)<r.length)throw Error("period alignment margin");
 if(row.slice(from-rowLo,to-rowLo)!==start.slice(from-origin-d,to-origin-d))throw Error("piece does not recur");
 return {...piece,steps};
}
function glue(d){
 const fs=d.matches.map(analyze);
 const common=fs.reduce((p,s)=>lcm(p,s.t),1);
 const results=[];
 for(let i=0;i+1<fs.length;i++){
   const a=fs[i],b=fs[i+1],jumpA=common/a.t*a.d,jumpB=common/b.t*b.d;
   if(jumpA>jumpB||a.m[2]!==b.m[0])throw Error("moving seam cannot stay between pieces");
   let min=-Infinity,max=Infinity;
   for(let h=0;h<common;h++){
      const n0=Math.floor(h/a.t)*a.d,n1=Math.floor((h+1)/a.t)*a.d;
      const right=a.steps[h%a.t][1]+n0;
      const left=b.steps[h%b.t][0]+Math.floor(h/b.t)*b.d;
      min=Math.max(min,right-Math.min(n0,n1)+14);
      max=Math.min(max,left-Math.max(n0,n1)-15);
   }
   results.push({oldCut:d.cuts[i],min,max,jumpA,jumpB});
 }

 // At each common phase, the cuts are disjoint and ordered. Across
 // common-period repetitions their separations can only increase.
 for(let h=0;h<common;h++){
   const cuts=d.cuts.map((cut,i)=>cut+Math.floor(h/fs[i].t)*fs[i].d);
   for(let i=1;i<cuts.length;i++){
     if(cuts[i]-cuts[i-1]<14)throw Error("piece seams overlap");
   }
 }
 return {steps:fs.map(x=>[x.t,x.d]),common,results};
}

return glue;
})();

const causalTruth="01110110";
function directEntry(machine,last){
 const [l,c,r]=machine, edge=2*last+48;
 let row=Uint8Array.from({length:2*edge+c.length},(_,i)=>{
   const x=i-edge;
   return +(x<0?l[((x%l.length)+l.length)%l.length]:x<c.length?c[x]:r[(x-c.length)%r.length]);
 });
 for(let t=0;t<=last;t++){
   const snapshot=row.join("");
   if(snapshot.includes("01101001101000"))throw Error("halt in the finite entry prefix");
   if(t===last){
      // At the outer ends we have more than one whole period
      // beyond the light cone. Locate the first left-tail and last
      // right-tail deviation using the outermost full periods.
      const left = snapshot.slice(0,l.length), right = snapshot.slice(-r.length);
      let i=0,j=snapshot.length;
      while(i<snapshot.length&&snapshot[i]===left[i%l.length])i++;
      while(j>i&&snapshot[j-1]===right[((j-1-snapshot.length)%r.length+r.length)%r.length])j--;
      function minimal(word,offset){
         const q=((offset%word.length)+word.length)%word.length;
         const rotated=word.slice(q)+word.slice(0,q);
         for(let d=1;d<=rotated.length;d++)
           if(rotated.length%d===0&&rotated.slice(0,d).repeat(rotated.length/d)===rotated)return rotated.slice(0,d);
      }
      return [minimal(left,i),snapshot.slice(i,j),minimal(right,j-snapshot.length)];
   }
   const next=new Uint8Array(row.length-2);
   for(let i=0;i<next.length;i++){
      const index=4*row[i]+2*row[i+1]+row[i+2];
      next[i]=+causalTruth[index];
   }
   row=next;
 }
}
function verifyGrowth(growth){
 const passed=[];
 for(const {machine, hit:[g,t,l,u,v,w,r]} of growth) {
    const actual=directEntry(machine,g);
    if(JSON.stringify(actual)!==JSON.stringify([l,u+w,r])||!pumpCert([l,u,v,w,r],t)) {
      throw Error("growing-word certificate failed");
    }
    passed.push(machine);
 }
 return passed;
}
function verifyPieces(decomposed){
 const machine=["10000100","0","01"];
 const actual=directEntry(machine,1680);
 const {l,w,r,cuts,matches}=decomposed;
 if(JSON.stringify(actual)!==JSON.stringify([l,w,r]))throw Error("piece entry failed");
 if(matches[0].m[0]!==l||matches.at(-1).m[2]!==r||
    matches.map(x=>x.m[1]).join("")!==w)throw Error("piece concatenation failed");
 for(const [i,piece] of matches.entries()){
   const start=i===0?0:cuts[i-1];
   const end=i===cuts.length?w.length:cuts[i];
   if(piece.lo!==start||piece.cut!==end||piece.m[1]!==w.slice(start,end))throw Error("invalid piece offsets");
 }
 const receipt=verifyTravelingPieces(decomposed);
 if(receipt.results.some(({oldCut,min,max})=>oldCut<min||oldCut>max)){
   throw Error("piece overlap does not persist");
 }
 return {machine,receipt};
}

const growthPlans = [
  {
    "machine": [
      "0010",
      "100",
      "0001"
    ],
    "hit": [
      200,
      54,
      "0111",
      "111001101001111111000100110111110001001101001101111100010011011111000100110111110001001101001101",
      "111100010011011111000100110111110001001101001101",
      "1111000100110111110001001101111100010011010011011111000100110111110001001101111100011100",
      "0111"
    ]
  },
  {
    "machine": [
      "0010",
      "110",
      "0001"
    ],
    "hit": [
      200,
      21,
      "1110",
      "01011111111110001110001001101111100011100010011011111000111000100110111110001110001001101111100011100",
      "01001101111100011100",
      "0100110111110001110001001101111100011100010011011111000111000100110111110001110001001101111100",
      "0111"
    ]
  },
  {
    "machine": [
      "0010",
      "110",
      "0111"
    ],
    "hit": [
      200,
      54,
      "1110",
      "010001111111111000100110111110001110001001101111100010011011111000100110111110001110001001101",
      "111100010011011111000100110111110001110001001101",
      "1111000100110111110001001101111100011100010011011111000100110111110001001101111100010011011",
      "1110"
    ]
  },
  {
    "machine": [
      "0011",
      "111",
      "0010"
    ],
    "hit": [
      200,
      54,
      "1110",
      "0111110100001110011011111000100110111110111110001001101111100010011011111000100110111110111110001",
      "001101111100010011011111000100110111110111110001",
      "00110111110001001101111100010011011111011111000100110111110001001101111100010011011",
      "1110"
    ]
  },
  {
    "machine": [
      "0110",
      "101",
      "0100"
    ],
    "hit": [
      200,
      42,
      "1110",
      "011001111100010000011011111000100110111110001001101111100010011011111000100110111",
      "1100010011011111000100110111",
      "1100010011011111000100110111110001001101111100010011011111000100",
      "1101"
    ]
  }
];
const travelingPieces = {
  "l": "11110001",
  "r": "0",
  "w": "00110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111011011101011100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111011101011100011000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001",
  "cuts": [
    190,
    510,
    740
  ],
  "matches": [
    {
      "m": [
        "11110001",
        "0011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111",
        "11000100110111"
      ],
      "lo": 0,
      "cut": 190,
      "t": 4,
      "d": -2
    },
    {
      "m": [
        "11000100110111",
        "11000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101110110111010111001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000",
        "10011011111000"
      ],
      "lo": 190,
      "cut": 510,
      "t": 30,
      "d": -8
    },
    {
      "m": [
        "10011011111000",
        "10011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111011101011100011000100110111110001001101111100010011011111000100110111110001001101111100010011",
        "01111100010011"
      ],
      "lo": 510,
      "cut": 740,
      "t": 36,
      "d": -4
    },
    {
      "m": [
        "01111100010011",
        "011111000100110111110001001101111100010011011111000100110111110001001101111100010011011111000100110111110001",
        "0"
      ],
      "lo": 740,
      "cut": 848,
      "t": 7,
      "d": 0
    }
  ]
};

function replay(sweep, early, limit=Infinity) {
 const approved = [];
 let transitions = 0;
 const rootSet = new Set(early.roots.map(machine => key(machine)));
 const seen = new Set();
 for(const [m,t,n,u,s] of [...lateLinks,...lateRepeats]) {
   if(!rootSet.has(key(m))||!rootSet.has(key(n))||checkLate(m,t,n,u)!==s) {
     throw Error("late tape equality failed");
   }
 }
 for(const [machine,width,first,last,count] of temporalPlans.slice(0,limit)) {
   if(!rootSet.has(key(machine))||seen.has(key(machine)))throw Error("unexpected temporal entry");
   const proof=checkTemporal(machine,first,last,width);
   if(proof.checked!==count)throw Error("temporal replay changed");
   approved.push(machine);
   transitions+=proof.checked;
   seen.add(key(machine));
 }
 for(const [machine,width,temporal,spatial,first,last,count] of spatialPlans.slice(0,limit)) {
   if(!rootSet.has(key(machine))||seen.has(key(machine)))throw Error("unexpected spatial entry");
   const proof=checkSpatial(machine,width,temporal,spatial,first,last);
   if(proof.checked!==count)throw Error("spatial replay changed");
   approved.push(machine);
   transitions+=proof.checked;
   seen.add(key(machine));
 }

 const provenGrowth = verifyGrowth(growthPlans);
 const provenPieces = verifyPieces(travelingPieces);
 const newEndpoints = [...provenGrowth,provenPieces.machine];
 for(const endpoint of newEndpoints){
   if(!rootSet.has(key(endpoint))||seen.has(key(endpoint)))throw Error("unexpected symbolic entry");
   seen.add(key(endpoint));
 }
 const result=coverage(sweep,{links:early.linksChecked,repeats:early.repeatsChecked},
   {links:lateLinks,repeats:lateRepeats},[...approved,...newEndpoints]);
 const exactValue = result.unresolvedDescriptions===0 ? sweep.maxObserved : null;
 if(exactValue!==null&&sweep.witnessResult[0]!==exactValue)throw Error("missing maximizer");
 return {windowCertificates:approved.length,transitions,growingWordCertificates:provenGrowth.length,
   travelingPieceCertificate:provenPieces.receipt,exactValue,...result};
}
const sweep = JSON.parse(readFileSync(process.argv[2], "utf8"));
const early = JSON.parse(readFileSync(process.argv[3], "utf8"));
console.log(JSON.stringify(replay(sweep,early),null,2));

