# 삼국지12 PK 와룡패치(CostModZ) 전장 패치 공개판 v0.1.1 — 적용 / 되돌리기
#   게임 자료는 들어 있지 않습니다. 내 게임의 원본 파일을 읽어 바뀐 부분만 이 묶음의 data 폴더에서 가져와 조립합니다.
#   적용.bat      : 게임 파일을 검사한 뒤 한꺼번에 적용 (원본은 이 폴더의 backup 에 보관)
#   되돌리기.bat  : 전부 원래대로
param([switch]$Restore, [string]$Game = '')
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot; $bak = Join-Path $here 'backup'; $data = Join-Path $here 'data'
$exeName = 'San12PK CostModZ.exe'
try { Start-Transcript -Path (Join-Path $here ('log_' + (Get-Date -Format 'MMdd_HHmmss') + '.txt')) | Out-Null } catch {}
trap { Write-Host ''; Write-Host ('오류: ' + $_) -ForegroundColor Red; Write-Host '아무것도 더 바꾸지 않고 멈췄습니다.' -ForegroundColor Red; try { Stop-Transcript | Out-Null } catch {}; break }
# 주의: PowerShell 변수 이름은 대소문자를 가리지 않아 $game 과 매개변수 $Game 은 같은 변수다. 후보 목록을 먼저 만든다.
$cands = @($Game, 'D:\Program Files (x86)\Steam\steamapps\common\San12WPK', (Split-Path $here -Parent), 'C:\Program Files (x86)\Steam\steamapps\common\San12WPK')
# Join-Path 는 없는 드라이브(예: D:)를 받으면 오류를 내므로 경로 문자열만 잇는다.
function ExeIn([string]$d) { if (-not $d) { return $false }; try { return (Test-Path -LiteralPath ([System.IO.Path]::Combine($d, $exeName))) } catch { return $false } }
$game = $null
foreach ($c in $cands) {
  if (ExeIn $c) { $game = $c; break }
}
while (-not $game) {
  $c = Read-Host '게임 폴더(San12PK CostModZ.exe 가 있는 곳)의 경로를 입력해 주세요'
  if ($c -and (ExeIn $c.Trim('"'))) { $game = $c.Trim('"') } else { Write-Host '그 폴더에 San12PK CostModZ.exe 가 없습니다.' -ForegroundColor Yellow }
}
Write-Host "게임 폴더: $game"
$items = @(
  @{ grp='cf04'; name='StageData_cf04'; arc='resfiles_23_pk.bin'; idx=22; off=64774068L; size=526364; mode='runs'; newsize=526364; file='StageData_cf04.runs';
     orig='0E13101004DAF071012A86F6B1E7F966403C77F3066FC1BDBCD144630038B639';
     new ='E1D6DFF268DA61EDEB203227324C084804D30E4DB90736BE237304C509D201BB'; filesha='578BBCEA3C1E5F313778A3B7E8B3ADEE16F7FFC885FEC2164E6604C65A4F1498' },
  @{ grp='cf04'; name='GridsRenderd_cf04'; arc='resfiles_23_pk.bin'; idx=18; off=63192948L; size=528400; mode='runs'; newsize=528400; file='GridsRenderd_cf04.runs';
     orig='797682D0BFD39A6980F73FFDB8EF8C1737A00143955A74FBC45F951272252FD5';
     new ='CF4DFF0EBEED20F367B7EA7BAD376E1C7ACEC305D0B9AAA1F8058B08F72C1BAF'; filesha='CDAD78381240C638A19F8CDD59B528D1C0D94B85893BC06DF326AED35DAD9E09' },
  @{ grp='cf04'; name='GridsRenderdStairs_cf04'; arc='resfiles_23_pk.bin'; idx=16; off=62136140L; size=528400; mode='runs'; newsize=528400; file='GridsRenderdStairs_cf04.runs';
     orig='16A26D45AD204208C9353032B69A5281E5934C05EB82F4D94F3FDAB502E07922';
     new ='5B2DA3CBB9F227B2E41300386926BEBD049C5D24AE07B0B95E8D9AE0AB82B01A'; filesha='B5ACB94EBC131C5E84D1BB7B424A6D75CAD49A0D06FAD1047EC0C4162470ECA6' },
  @{ grp='cf04'; name='BtlMapInfo_cf04'; arc='resfiles_23_pk.bin'; idx=30; off=83898500L; size=1132544; mode='runs'; newsize=1132544; file='BtlMapInfo_cf04.runs';
     orig='F1E87051F35947114517DBD20E32E04F312A947C80D3CA7663874A884E8B152F';
     new ='D1B15EC688CF2B188713645A9DB251B18CD2B679D2B1F7A19BFAD0A88B4CE714'; filesha='C88C5C3D9AF5C7F28689D0EA123EA8A6BAB8ECA6A2BF67FCFB6535CDAAB9813E' },
  @{ grp='공통'; name='BtlMapConfig_pk'; arc='resfiles_23_pk.bin'; idx=73; off=105982700L; size=19200; mode='runs'; newsize=19200; file='BtlMapConfig_pk.runs';
     orig='B8EAE495C4D008B661CB2DFAD137551EEAB95B2E08E20F23E33DD4FB75DCE68E';
     new ='4F0F20C7BAA62CDBB9910F7280AED891BEA6C40078F1179F26E3803F4DFD2387'; filesha='0D8E4B639E36BF7E38C141672EE4277A6DCACE7028AAE899C3B4A44E0426E32D' },
  @{ grp='공통'; name='AI설정_pk'; arc='resfiles_23_pk.bin'; idx=72; off=105982568L; size=128; mode='runs'; newsize=128; file='BtlMapAIFlags_pk.runs';
     orig='691661D834C53B6326AC22DE00A492D0E55C390C195C1DAA0D78924DA023C801';
     new ='A2B581A983BA4730A7415D6F98D43F86039A5970318A0DB580CB4DDCBA8B20CE'; filesha='02F1A46711B6ADEBF6A339EB8EDCC54F4F52DE15C69A916ADC3D41FAEA855FA3' },
  @{ grp='cf04'; name='Obj_cf04'; arc='resfiles_23_pk.bin'; idx=8; off=11531828L; size=1036; mode='append'; newsize=1996; file='BtlObjRelocatable_cf04_SH.s12';
     orig='D984085E4F46BD8A01F72154A72A2BD96CD56A25AC2A9370099963666FA3CEE6';
     new ='34B40EFA191EB45BB4B4964D92AFE551B8A533FB07847A05E31FD591DAFD11EC'; filesha='34B40EFA191EB45BB4B4964D92AFE551B8A533FB07847A05E31FD591DAFD11EC' },
  @{ grp='cf04'; name='LZP_cf04'; arc='resfiles_23_pk.bin'; idx=3; off=6591436L; size=2388256; mode='append'; newsize=4029900; file='LZP_cf04.mix';
     orig='92EA3928FCBA1AC46D5CCB9A0C8EE549E9A88A6EE0AFE40BD8E4C503234B57AB';
     new ='7100E2DC1F9A599EC11FD41FB748D1AB47FB5F41749AD82A538BDD1813E34282'; filesha='D4AFC1224696DC7B3EC58318541ADEE6BE0289F7B14B0288B2E0EE89340D1889' },
  @{ grp='cf04'; name='Color_cf04'; arc='resfiles_23_pk.bin'; idx=10; off=11534100L; size=16515072; mode='runs'; newsize=16515072; file='Color_cf04.runs';
     orig='2CA79EA262DA40E99B0C87720285F44D9CAD6AD406D4236E5FB5B655A5F4426A';
     new ='A8767DC0019C3C9371651402421628539B4EA390452DC49F427FF0B031FD28E2'; filesha='B50429A7854BEBFFBDF44183EF6EB80129A2245D0EF19B9C193D4F7193DE8F55' },
  @{ grp='cf04'; name='Z_cf04'; arc='resfiles_23_pk.bin'; idx=26; off=66859036L; size=8257536; mode='runs'; newsize=8257536; file='Z_cf04.runs';
     orig='848B3CF67C12C7075CD552D5B5177C3F28DEC387F9235D57576B9CCB52A11DFD';
     new ='42B79D054857D88F3761165B48B460FE98417334C8AC078B88394612FA55B95A'; filesha='B58BA593FEC8237AC0F23C0ACC32D3A365E410E41B26357904799B26222D815A' },
  @{ grp='cf04'; name='XY_cf04'; arc='resfiles_23_pk.bin'; idx=12; off=44564252L; size=8257536; mode='runs'; newsize=8257536; file='XY_cf04.runs';
     orig='DD0D251DE6BF94EA86219795CBC57790F55495BA195CB6B09F79F5ED0E5B8540';
     new ='00191C6B5AFC475CDAC05CB8C69208956B46DE7CDCA3462CEA1D99A146C18A47'; filesha='00D2057624A55CECB46C8D08AC0F73E190602AC2F74AD0BEF77E481E59854FBF' },
  @{ grp='cf04'; name='Pick_cf04'; arc='resfiles_23_pk.bin'; idx=24; off=65826804L; size=516112; mode='runs'; newsize=516112; file='Pick_cf04.runs';
     orig='B4527B0F7C2AFDFD1BE75C22EADB960F38C5F51AB4C6B130DABAEB110F46C2DE';
     new ='AAB856E7BB7E34A4045EAF8BC8F28E136CD936D68D18477E6084C32AE888A7B6'; filesha='5FACD8955CA2438CA14B3AFFF7EBD7E8F90218180C74D57BAD5CEDA92B240BF2' },
  @{ grp='cf02'; name='StageData_cf02'; arc='resfiles_00.bin'; idx=85; off=-1L; size=526364; mode='runs'; newsize=526364; file='StageData_cf02.runs';
     orig='9998743649E551AC6F7BBDBAAD7C43B947C1D30EBA13A371494404CE59601AD3';
     new ='FE23D7198A3133DE711C5988741B5F2F6DD95D8E020C2EB0BB7521C4CB236EF0'; filesha='469D876AA7664F073E36F7FD05AF797BF912AD753DCA6350686629268CDC5B0F' },
  @{ grp='cf02'; name='GridsRenderd_cf02'; arc='resfiles_00.bin'; idx=79; off=-1L; size=528400; mode='runs'; newsize=528400; file='GridsRenderd_cf02.runs';
     orig='173759506E6856DDE2AFCA8F22BF2C8F11DAE47D6B42E3542CCA685F50AB02B0';
     new ='623D3A619D2EC36DEC9726A2875DB6F0D4ADF122B4A4BB614AB9CB2F6E44BA7A'; filesha='161720D5374B1801AD9676C70CE8460DD8CE221B55096783FFA184F60DEBDA20' },
  @{ grp='cf02'; name='GridsRenderdStairs_cf02'; arc='resfiles_00.bin'; idx=76; off=-1L; size=528400; mode='runs'; newsize=528400; file='GridsRenderdStairs_cf02.runs';
     orig='173759506E6856DDE2AFCA8F22BF2C8F11DAE47D6B42E3542CCA685F50AB02B0';
     new ='423C520EAAE3FD74A821F86F3178B034660192322A7A83AC244D4850D226FBB8'; filesha='D9D992A49BF6D545BFD861EF2BB7BBF818C2E4F51C17EF8E5BB10C79E6787AD9' },
  @{ grp='cf02'; name='BtlMapInfo_cf02'; arc='resfiles_05_pk.bin'; idx=19; off=21442688L; size=1132544; mode='runs'; newsize=1132544; file='BtlMapInfo_cf02.runs';
     orig='21DF2E2999D9782CEFEC7003A9A2AD9F200615344409739EE4BBD10EFB12FD9B';
     new ='DFD4ADF0B7D9DAC10A722C3518D450AE21DF1F04EFF0EB893B8ABFC2E320C0FD'; filesha='6EB6E5F964FB11A8A520EDD6FFC50909AFA3326FE68EBB6E1397341C72FC395A' },
  @{ grp='cf02'; name='Obj_cf02'; arc='resfiles_23_pk.bin'; idx=6; off=11529748L; size=1036; mode='append'; newsize=1612; file='BtlObjRelocatable_cf02_KN.s12';
     orig='5D63C16AB93378F1C2E7906F7A3EC1313D4C28AA1DA37B6B637FC737DF858FA2';
     new ='77BC72F58A1DC41A3477AF353344E7279C6691220B5B01070418320D70144AD8'; filesha='77BC72F58A1DC41A3477AF353344E7279C6691220B5B01070418320D70144AD8' },
  @{ grp='cf02'; name='LZP_cf02'; arc='resfiles_23_pk.bin'; idx=1; off=2204772L; size=2387376; mode='append'; newsize=3976138; file='LZP_cf02.mix';
     orig='F1FD6C8E7D836518EB51FAD4C0924E0FAF1BBF515F768DA7C5B1083409513D18';
     new ='C4A606C4F16A7AB777368BF339032410E80BA5535A23723ADA17A5A1A2D60E8A'; filesha='AD69320B0F5C261304E1BBF186038B5CB3966BBCCA0F2C4EABEFD6F2723842C5' },
  @{ grp='cf02'; name='Color_cf02'; arc='resfiles_00.bin'; idx=55; off=-1L; size=16515072; mode='runs'; newsize=16515072; file='Color_cf02.runs';
     orig='9D6ECEA2E3E446FEDF21327EAFD622C94109DD727C6F1C1D667BFA56689295B5';
     new ='164B7349697DA8516E83E48B807095B0F720AF85FA911D77A86F10F9E8EE19F3'; filesha='3354363445352D3B8B1994D3D18FAB54FCFD1FCE19FC6AD7AC3946111F85F8FD' },
  @{ grp='cf02'; name='Z_cf02'; arc='resfiles_00.bin'; idx=61; off=-1L; size=8257536; mode='runs'; newsize=8257536; file='Z_cf02.runs';
     orig='FC196730C1B8D8C123BF60952FBFBEC5FC23FE215D874DB48B4C077969454BAA';
     new ='F9E42315D41BD87458D199C86BE853EABFFFE42F43076325A19F9309C8A08BDB'; filesha='AAE6C530BA9F6A75C0F24092936468283D37DDAC06F053B5DD4E07775227408D' },
  @{ grp='cf02'; name='XY_cf02'; arc='resfiles_00.bin'; idx=58; off=-1L; size=8257536; mode='runs'; newsize=8257536; file='XY_cf02.runs';
     orig='A511EE827E66424826E84B02580CB3528B6E421E0CCFD7D55C091F822C891D37';
     new ='3DB5C4C9A3949E705F9B8AF51915EB3B7C5B8416C3D7C014D0C6994CC0370730'; filesha='C85CAB429F224C96349F59BFBF1A24C7E928D6F9849D59AC80DB13668FFF9BC4' },
  @{ grp='cf02'; name='Pick_cf02'; arc='resfiles_00.bin'; idx=52; off=-1L; size=516112; mode='runs'; newsize=516112; file='Pick_cf02.runs';
     orig='7F05E32984918EB8E6B6C6B3D2D6C7C4F564247166AAEE41612134E67857B4D4';
     new ='38155ACC8D0C27F9E3C2B8F66BEA57024933352F073304D92480EE342111CCDB'; filesha='BAD35DD0EC2AD14A7E84FA6012191CD36A9BE4F9D7627FDC57B8FE7E610B7110' },
  @{ grp='cf03'; name='StageData_cf03'; arc='resfiles_00.bin'; idx=86; off=-1L; size=526364; mode='runs'; newsize=526364; file='StageData_cf03.runs';
     orig='91D0F4A8CF01AD2991F210BEDDEDE10B7ADEFC5478A7259A7A8F02E6D3A4D91A';
     new ='1D39FA111B9F7419C3A65F9268BA12A7BD399FE114B12F204E83FEEBB3D73A40'; filesha='580CFB8723928D44289F81FE43D6855E1A7A69FF9979C979DAD6BDC2A2BEC3DD' },
  @{ grp='cf03'; name='GridsRenderd_cf03'; arc='resfiles_00.bin'; idx=80; off=-1L; size=528400; mode='runs'; newsize=528400; file='GridsRenderd_cf03.runs';
     orig='6F6F1F2B9C5779496FB5DAB688941D59D4B27B2FD84B320921C01ABBC3A9C952';
     new ='9852498CA88C468D6629BD65DE144724DAB688D7FE43D01101EB9AFC99F37792'; filesha='53858CDE37C984AE15920146396F603418F7BB8CB4E24F63B603FF3E00ED7DC5' },
  @{ grp='cf03'; name='GridsRenderdStairs_cf03'; arc='resfiles_00.bin'; idx=77; off=-1L; size=528400; mode='runs'; newsize=528400; file='GridsRenderdStairs_cf03.runs';
     orig='6F6F1F2B9C5779496FB5DAB688941D59D4B27B2FD84B320921C01ABBC3A9C952';
     new ='EADB55438F524B7A53EA76E1FC819008149B58960A6B7FB23924F018237E4F1D'; filesha='BA66DD58D197A93B1A3D566CBC75ACB599C2607C967E8FD2DA0EA0F9EF403165' },
  @{ grp='cf03'; name='BtlMapInfo_cf03'; arc='resfiles_05_pk.bin'; idx=20; off=22575236L; size=1132544; mode='runs'; newsize=1132544; file='BtlMapInfo_cf03.runs';
     orig='6FDDAE3DDBB6F6D8C19B80A155DE2628B4B9DD20462C9D24936D86F6947CCFDC';
     new ='7B65764B34E796CB3A33976710E90ECBA8B088EB6D71F10EA56311F5D455C352'; filesha='17C99AC22CFF3F51E901EEF6F752A8AE7C6E7F17FE4459FBB852CC42664EFC87' },
  @{ grp='cf03'; name='Obj_cf03'; arc='resfiles_23_pk.bin'; idx=7; off=11530788L; size=1036; mode='append'; newsize=1804; file='BtlObjRelocatable_cf03_HS.s12';
     orig='0B1E9A0DA96EA38F1DFC42B28637BD0BF01DA0133289B01990E19110F6581861';
     new ='0275F23A107375E3257259A8BFB671619E190140A1AD3A1017FF4FCB57AE203F'; filesha='0275F23A107375E3257259A8BFB671619E190140A1AD3A1017FF4FCB57AE203F' },
  @{ grp='cf03'; name='LZP_cf03'; arc='resfiles_23_pk.bin'; idx=2; off=4592152L; size=1999280; mode='append'; newsize=3820238; file='LZP_cf03.mix';
     orig='AA46AB03B6403D5F38E174E5D709B1699FC70BD3BCF8EE901AE9CFB74351193B';
     new ='7065E632F886F447BC6922A8CD48ABF8175B37D9B349CED047FFA9112B28D6A0'; filesha='AFFFE444EDCB97C9C77261A9C403FD23D9FE53F5008C2867C97B65C7F308EBAB' },
  @{ grp='cf03'; name='Color_cf03'; arc='resfiles_00.bin'; idx=56; off=-1L; size=16515072; mode='runs'; newsize=16515072; file='Color_cf03.runs';
     orig='9CCE9DFD0914FF3F3DB4AAC6A680532E3152A4A5016BE2AE5BF93552B149FD5D';
     new ='BC11764A82C1FC81559CF0F06942AAB56817C0922CD2134A16C8E0E25122CFD8'; filesha='7D8811958B3C0CE5D60B2CD2EB75C7018926FC4EADCB5C4AAEDB72A16C9FAB96' },
  @{ grp='cf03'; name='Z_cf03'; arc='resfiles_00.bin'; idx=62; off=-1L; size=8257536; mode='runs'; newsize=8257536; file='Z_cf03.runs';
     orig='2FEA625B84BE317EEAE093F5AA393231AF98D179DC09FA5DC0DAD024582B6627';
     new ='776828EF354DBEFC48598569BEE55AC32F6D4F8F7548714B44471F4D8E508388'; filesha='AB61EA9259597C59B818D3B83C9163D1E8E0732386C2F403575CB15EFE776BDB' },
  @{ grp='cf03'; name='XY_cf03'; arc='resfiles_00.bin'; idx=59; off=-1L; size=8257536; mode='runs'; newsize=8257536; file='XY_cf03.runs';
     orig='D37BC597443DB99557663C3A00038C38DFCA24F2671FADAAE58AA221172235AE';
     new ='93298CCE11041E52FB6FED59D967ECAB59DF7420A39353A38A89C47903D63AC5'; filesha='2FDBA36A1BC6F967F114D99471F9BF6809C49CC397387779564AD432C21B1E55' },
  @{ grp='cf03'; name='Pick_cf03'; arc='resfiles_00.bin'; idx=53; off=-1L; size=516112; mode='runs'; newsize=516112; file='Pick_cf03.runs';
     orig='9D76554CE8C6B1C721D26650BDCF92B18BC6CEC4D52C97213379042AC0CC74BD';
     new ='3450287D61BDA647E54484F4CA11106E1BFB3D5134EB293AB6E91574B0EF0040'; filesha='B1D8C1C0EE9D16FC7FB0AA73178C30DB2B5798B6911571A54FAE5EA1ED0E5604' },
  @{ grp='cf05'; name='StageData_cf05'; arc='resfiles_23_pk.bin'; idx=23; off=65300436L; size=526364; mode='runs'; newsize=526364; file='StageData_cf05.runs';
     orig='F2EEE21A34CB7D3289B8A23A97DEC71AA390601C13C186D2BF3A21125D05ED49';
     new ='A6CB7EFB14868E4C94885BE48E03705D19B42041E875F5EBC62E68923ECEEF5F'; filesha='AE94301B76D789EA04029B1C1BC83A8F7FB478C97AF86425E482213C9B67587E' },
  @{ grp='cf05'; name='GridsRenderd_cf05'; arc='resfiles_23_pk.bin'; idx=19; off=63721352L; size=528400; mode='runs'; newsize=528400; file='GridsRenderd_cf05.runs';
     orig='4EC31B4793D121D9E3CC11784DBDA33FF345D4F060333FDD44459B7FC68E4CAB';
     new ='3D877473A88EEEDBC4F7B0CA892D84A097610F8A17A9D3DADD2C3765E3B701AC'; filesha='8782391248D61A79F28C059F48371DDE0ABE978C4BD11300C1690E6385B4A60A' },
  @{ grp='cf05'; name='BtlMapInfo_cf05'; arc='resfiles_23_pk.bin'; idx=31; off=85031048L; size=1132544; mode='runs'; newsize=1132544; file='BtlMapInfo_cf05.runs';
     orig='42FFBAA5F5B522712252BAC4B2EECEB271882B28258C13C52EA5F9115752C206';
     new ='279C2E7EC74255F6C4680021FB8474995BFD328E3D8268FBB176424EEAEB16A0'; filesha='969FFE5B9BDDFD6514612BD0C7ADBA0D791F6A71A2E477C44C76614360C84D15' },
  @{ grp='cf05'; name='Obj_cf05'; arc='resfiles_23_pk.bin'; idx=9; off=11532868L; size=1228; mode='append'; newsize=2124; file='BtlObjRelocatable_cf05_KS.s12';
     orig='D1D52E9E7BC81A251C104E7D7FF101CA80E204D5314EEFD86098C2068DC20592';
     new ='B325BA023AEA8291371BC0D83667BECD26F9D1DE9B6D9C07AB0A1008D817168F'; filesha='B325BA023AEA8291371BC0D83667BECD26F9D1DE9B6D9C07AB0A1008D817168F' },
  @{ grp='cf05'; name='LZP_cf05'; arc='resfiles_23_pk.bin'; idx=4; off=8979696L; size=2548816; mode='append'; newsize=4567181; file='LZP_cf05.mix';
     orig='21C179B2794985B679694D5A258B9A224110EE291DBBA6736204188B5DB6246D';
     new ='5FAC1DA0FDF6F8020F69F7C66DDFE11827C4756A045FFB5BD8DF6EBBA114CE29'; filesha='71EAE0D2AFD377A69623364C544C321AC9629ED9911EAF244509BD4A0AD1EBA8' },
  @{ grp='cf05'; name='Color_cf05'; arc='resfiles_23_pk.bin'; idx=11; off=28049176L; size=16515072; mode='runs'; newsize=16515072; file='Color_cf05.runs';
     orig='71584FA017E22F30FB39B3AE59233C06F4C3E5E4CC517E02BCA751EC8C694F9D';
     new ='6EDA916AD1AEB30C3403D8872D39965E7593CF2F226ED0B0952B8128D791B00B'; filesha='DCC897E1CA2E653B8402575E9140A10F31097C51D9D4DA602D11B019963EAFE1' },
  @{ grp='cf05'; name='Z_cf05'; arc='resfiles_23_pk.bin'; idx=27; off=75116576L; size=8257536; mode='runs'; newsize=8257536; file='Z_cf05.runs';
     orig='F27A545AE9AB9FFD26100A8C8B3E3DB85C3B7275B49CC7DF0D141C1659B1BEA5';
     new ='91DB14EF7B0F3B22A6F974297AA5DA34ADF2E54E20D87A8A2F85C4CFAF75D953'; filesha='A46775A7B758F68056979826EB23C317C29D4B34444C32010DC9021C97D114B9' },
  @{ grp='cf05'; name='XY_cf05'; arc='resfiles_23_pk.bin'; idx=13; off=52821792L; size=8257536; mode='runs'; newsize=8257536; file='XY_cf05.runs';
     orig='2EC7DE4E5327190081B59D9287D2774F1C598BEB1989384641E008CDE40A1B5C';
     new ='FD83C3FAEB0E22DD31B87735F345380DDA5A47BDC0D4739482C65A50375343DA'; filesha='32F49F2E5F6E5903623D3A59B839701D1296814173D194D1BF0107AF57A829A6' },
  @{ grp='cf05'; name='Pick_cf05'; arc='resfiles_23_pk.bin'; idx=25; off=66342920L; size=516112; mode='runs'; newsize=516112; file='Pick_cf05.runs';
     orig='74A524D8F82A86B0F59A2DB0059C458D64A565BD219416D218EE78F22F45F993';
     new ='32B9E4544AC8DFBEAB5C7CB203E7F8803CA96E917D2387970FA518C06C1640CE'; filesha='CDA7C83343481E745D27A3701C21B5AB761BF82B6C420CACC49E51658CC6A521' },
  @{ grp='cf01'; name='Obj_cf01'; arc='resfiles_23_pk.bin'; idx=5; off=11528516L; size=1228; mode='append'; newsize=1420; file='BtlObjRelocatable_cf01_CG.s12';
     orig='5D7FDFF1623A39797B03E3FC0CD80D7D8FD93F5C89D72BA66D8351E49555C12A';
     new ='02DDF51C199A5D25394F8E9E211EE67AC5B0AE112120011A8C05301BE03A37CA'; filesha='02DDF51C199A5D25394F8E9E211EE67AC5B0AE112120011A8C05301BE03A37CA' },
  @{ grp='cf01'; name='LZP_cf01'; arc='resfiles_23_pk.bin'; idx=0; off=992L; size=2203776; mode='append'; newsize=3921386; file='LZP_cf01.mix';
     orig='ACB3F9B9FBE358F3A0F4EFD897A602D27C56554FFC43E0474F5E6919EB8750F6';
     new ='2E9B7B03C2F91473EF349E37838BCD4D263878469DE2185144110EFBE2FC21C0'; filesha='631C3B843471D7C7D3F5748FDF76CA1C8377E9C40A904D01DA03C00AFCC71E81' },
  @{ grp='진양'; name='진양_Color_KH'; arc='resfiles_02.bin'; idx=31; off=79996028L; size=16515072; mode='runs'; newsize=16515072; file='Color_KH.runs';
     orig='CB8EC404BC310E6F8AADD451DE350232F6220BBE6BADB4A309E22CC090EE4422';
     new ='FC9159416DE1D567E102506E404316B22C7970F2A99ECBFC4EBCEC622907E3EA'; filesha='7D233D552552FF0E2DFA4BB8E1FEEB8085C377B8A0E63E7BF2D71CD2202DEF67' },
  @{ grp='진양'; name='진양_XY_KH'; arc='resfiles_03.bin'; idx=4; off=33032984L; size=8257536; mode='runs'; newsize=8257536; file='XY_KH.runs';
     orig='00173A2EB02F56148289DDA39EA7C0A955CABFE2F7612D601917E5B80162DB42';
     new ='81DA6AFB778EDE1276233CB6BC5F56A8D68AC88E16E9C9A352AEFD79E4190C88'; filesha='72DEE248F6D1E6EA7F7DA1052D426EC4AFF35C703AB784EEF3DC260A4D3964EF' },
  @{ grp='진양'; name='진양_Z_KH'; arc='resfiles_03.bin'; idx=49; off=404622284L; size=8257536; mode='runs'; newsize=8257536; file='Z_KH.runs';
     orig='4DE2596BDEEB248BC25561C4978E9CE3D8849414CB5147473D9311DB4DF7D4C5';
     new ='C589DF8EDC1A2B45C8358E2B9767ECEA42944F86ED2FF4EAE2D52E23516B7E85'; filesha='046B4F528E92DFAF7CBF87CEB09D74CF0E33100CCE10CE7F89A6137C3B5C67E6' },
  @{ grp='진양'; name='진양_MiniMap_KH'; arc='resfiles_03.bin'; idx=283; off=882214544L; size=262188; mode='runs'; newsize=262188; file='MiniMap_KH.runs';
     orig='BD9842B934833C07AE59E1DFD24B98F8B847E04267434CA8BFE05597A8B1FD85';
     new ='2A9A9AB8ECA3AC20E5619D3DA5D78A358F379258241664E58963496DA45C68C0'; filesha='F55CFFA4058BA4DF713C3ECA7B6019CFF6D2707518BCA0C8A40F72111150E76F' },
  @{ grp='진양'; name='진양_MidMap_KH'; arc='resfiles_25_pk.bin'; idx=63; off=92626052L; size=1048620; mode='runs'; newsize=1048620; file='MidMap_KH.runs';
     orig='DE791A72D68168BA2BAC1734926F858AD332EAEB4A1D28C3A32B464CD19CE41B';
     new ='B7B6C906954E9B9B261DB02A6758332C4B0A1057022132790B49FE5C35C4145F'; filesha='39EFDBE668412A467357601A3BB3EB925EE8E791A6A28BA3AC87CF6F75D54C4A' },
  @{ grp='cf05'; name='GridsRenderdStairs_cf05'; arc='resfiles_23_pk.bin'; idx=17; off=62664544L; size=528400; mode='runs'; newsize=528400; file='GridsRenderdStairs_cf05.runs';
     orig='4EC31B4793D121D9E3CC11784DBDA33FF345D4F060333FDD44459B7FC68E4CAB';
     new ='28B374E8598295F84062EF06BF0BEE322D68AA24B8A0C52A71965589C3A9EC78'; filesha='3A6A5C6FAF709F266BD1C0DB3A636662BB7ED744FDF6AA4DA041BCD4A67A5673' }
)
$must = @(
  @{ name='진양 지형(StageData)'; arc='resfiles_03.bin'; idx=328; off=895069888L; size=526364; orig='90B826EC23E3CC898FE20BA31E55D18C245D36065CF09AD2CBC24A61A5FEED99' },
  @{ name='진양 길찾기(Fixed)'; arc='resfiles_05_pk.bin'; idx=4; off=4454468L; size=1132544; orig='D77CE58A3D17EC527CC4AA05F5A1E2E773ACF0EC5B1364FFE6FB7C3AF6870A04' },
  @{ name='진양 오브젝트'; arc='resfiles_25_pk.bin'; idx=31; off=83149156L; size=1612; orig='EE4C87149FC03AC17E36B0AD272B88AA27750D1F1D01AD2DCB203529309E2C53' },
  @{ name='진양 그림묶음'; arc='resfiles_25_pk.bin'; idx=4; off=12051272L; size=3047040; orig='120F2795437DD8AEC2B75B3BC4948C95D388ACF76CFAA86E59050D3F537FE0FA' },
  @{ name='AI 지점(원판)'; arc='resfiles_22_pk.bin'; idx=0; off=40L; size=19200; orig='5B6761A32EAC540D0BF7E6FC6AE8C1D62129312A843FF8F0B6081388222E94A0' }
)
$patches = @(
  @(198051L,'83F80E7527','E9D65E1237'),
  @(198188L,'83F80E7506','E9CF5D1237'),
  @(198284L,'83F80E7506','E9995D1237'),
  @(198380L,'83F80E7506','E9635D1237'),
  @(227339L,'8B049DD860E301','E9B7EC11379090'),
  @(228735L,'8B0485D860E301','E964E711379090'),
  @(235899L,'8945E48945','E9804A1237'),
  @(252653L,'8B1C85987BE301','E9B98911379090'),
  @(263152L,'81C6E8540000','E90BE1113790'),
  @(263221L,'8B45FC8B0883C004894E5C8945FC','E9F9601137909090909090909090'),
  @(321847L,'83FF2D0F','83FF320F'),
  @(615820L,'33C0EB07','2C2D9090'),
  @(636101L,'8B0485D860E301','E94AB00B379090'),
  @(1343993L,'73','74'),
  @(1344150L,'0F83','0F84'),
  @(1344348L,'73','74'),
  @(1344451L,'73','74'),
  @(27475960L,'18D9E301','006F5537'),
  @(27476032L,'12070000','14070000'),
  @(27476036L,'13070000','00000100'),
  @(32849944L,'00000000','15070000'),
  @(32850200L,'00000000','16070000'),
  @(32850456L,'00000000','14070000'),
  @(32850712L,'00000000','1A070000'),
  @(32850968L,'00000000','1B070000'),
  @(32851224L,'00000000','1C070000'),
  @(32851528L,'00000000','17070000'),
  @(32851532L,'00000000','18070000'),
  @(32851536L,'00000000','19070000'),
  @(32853760L,'0000000000000000000000000000000000000000','72657366696C65735F6E65776D61702E62696E00'),
  @(32854016L,'0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000','8B14850060553785D2740389D0C383F80E7506B818020000C38B0485D860E30105C3030000C3CCCCCCCC8B14850061553785D2740389D0C383F80E7506B817020000C38B0485D860E30105D0020000C3CCCCCCCC8B14850062553785D2740389D0C383F80E7506B812020000C38B0485D860E301055C040000C3CCCCCCCC8D0C4001D18B0C8D0066553785C9740889C868C1114300C383F80E750668A8114300C368CF114300C3CCCCCCCC8B1C8DB463553785DB75078B1C85987BE30168F4E64300C3CCCCCCCC8B049D0064553785C0750C8B049DD860E30105B20600006817844300C3CCCCCCCC518B0C850065553785C9740989C859688B894300C3598B0485D860E3010597060000688B894300C3CCCCCCCC8B0C850064553785C9740389C8C38B0485D860E30105B2060000C3CCCCCCCC8B45FC8B0883C0048945FC85C97F098B4D088B89E8540000894E5C6843104400C3CCCCCCCC'),
  @(32886784L,'0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000','56576BC9188DB140F055378D7DE4B906000000F3A55F5E68DEA54300C3CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC0900000007000000000000000800000009000000FFFFFFFF06000000090000000700000000000000FFFFFFFFFFFFFFFF06000000090000000000000007000000FFFFFFFFFFFFFFFF06000000000000000700000009000000FFFFFFFFFFFFFFFF0600000007000000000000000800000006000000FFFFFFFF000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000505257A1CCB02D038B808C78070083E82D83F804760B8B433C83E82D83F804772B6BC0280580F1553731D28B3C9085FF7E0789BC96E85400004283FA0972EC8B782485FF7E0689BE0C5500005F5A5881C6E854000068F60F4400C3CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC0000000000000000000000000000000064000000640000000000000000000000000000002C01000020030000C8000000000000000000000064000000640000000000000000000000000000002C01000020030000B0040000C80000000000000064000000640000000000000000000000000000002C0100002003000020030000200300004C04000064000000640000000000000000000000000000002C0100002003000020030000200300000000000064000000640000006400000064000000000000002C010000'),
  @(1611360L,'83F827770B','E99B50FD36'),
  @(281566L,'8B45F489459C','E91D9D113790'),
  @(615806L,'83F8327204','E9DD830C37'),
  @(636095L,'05B2060000','0556020000'),
  @(164107L,'83F904','83F900'),
  @(147667L,'83F804','83F801'),
  @(150877L,'83F904','83F901'),
  @(110611L,'0F8EBF000000','909090909090'),
  @(32887552L,'000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000','83F827771F83F80B742083F817741B83F81B741683F81D741183F825740C6865A25800C36870A25800C35256575369D0D05200008B540A0885D20F84B200000039020F85AA000000BF80F455373907740583C714EBF78B723489F3C1EB1181E3FF00000081FBFF000000752581E6FFFF01FE8B5F04C1E31109DE8972348B5F08895A6C8B5F0C895A708B5F10895A74EB053B5F04755C8B7F0483EF2D6BFF2881C780F1553731F68B1CB785DB7F0383CBFF899CB2C40000004683FE0372E98B5F0C85DB7F05BBFF1F00008B7724C1E60D09F3899AD000000031F68B5CB71085DB7F0383CBFF899CB2D40000004683FE0572E85B5F5E5AE923FFFFFFCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC170000002E0000001D0000001B0000001E000000250000002F00000027000000FFFFFFFFFFFFFFFF1B0000003100000017000000FFFFFFFFFFFFFFFF1D00000030000000220000001A000000FFFFFFFF0B0000002D0000000E0000000C000000FFFFFFFF000000000000000000000000000000000000000000000000000000008B45F451528B0D00913D038B493C83E92D83F90477186BC9288B55FC83FA03770D8B8C9180F1553785C97E0289C85A5989459C68E4574400C3CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC83F832731583F82D720705F0060000EB0B8B0485B064E301EB0231C06897714900C3')
)
$exe = Join-Path $game $exeName
$arcName = 'resfiles_newmap.bin'; $arcSha = '2E656EBA52F613963993107EE583D7AF61C274C95D38628E8B5590C1B18D59FA'
$sha = [System.Security.Cryptography.SHA256]::Create()
function HashOf([byte[]]$b) { ($sha.ComputeHash($b) | ForEach-Object { $_.ToString('X2') }) -join '' }
function Hex([byte[]]$b) { ($b | ForEach-Object { $_.ToString('X2') }) -join '' }
function FromHex([string]$h) { $b = New-Object byte[] ($h.Length/2); for ($i=0; $i -lt $b.Length; $i++) { $b[$i] = [Convert]::ToByte($h.Substring(2*$i,2),16) }; return ,$b }
function ReadAt($path, [long]$off, [int]$size) {
  $fs = [System.IO.File]::Open($path, 'Open', 'Read', 'ReadWrite')
  try { $buf = New-Object byte[] $size; $null = $fs.Seek($off, 'Begin'); $n = 0
        while ($n -lt $size) { $r = $fs.Read($buf, $n, $size - $n); if ($r -le 0) { break }; $n += $r }
        if ($n -ne $size) { throw "읽기 실패: $path" }; return ,$buf } finally { $fs.Close() }
}
function WriteAt($path, [long]$off, [byte[]]$buf) {
  $fs = [System.IO.File]::Open($path, 'Open', 'ReadWrite', 'None')
  try { $null = $fs.Seek($off, 'Begin'); $fs.Write($buf, 0, $buf.Length); $fs.Flush() } finally { $fs.Close() }
}
function TocOf($path, [int]$idx) {
  $b = ReadAt $path 0 16
  if ([Text.Encoding]::ASCII.GetString($b,0,4) -ne 'LINK') { throw "묶음 형식이 아닙니다: $path" }
  if ($idx -ge [BitConverter]::ToUInt32($b,4)) { throw "목차 범위 밖: $path $idx" }
  $e = ReadAt $path (16 + 8L*$idx) 8
  return @([long][BitConverter]::ToUInt32($e,0), [long][BitConverter]::ToUInt32($e,4))
}
function SetToc($path, [int]$idx, [long]$off, [long]$size) {
  $e = New-Object byte[] 8
  [BitConverter]::GetBytes([uint32]$off).CopyTo($e,0); [BitConverter]::GetBytes([uint32]$size).CopyTo($e,4)
  WriteAt $path (16 + 8L*$idx) $e
}
function ApplyRuns([byte[]]$b, [byte[]]$r) {
  $i = 0; while ($i -lt $r.Length) { $o = [BitConverter]::ToUInt32($r,$i); $n = [BitConverter]::ToUInt32($r,$i+4); [Array]::Copy($r, $i+8, $b, $o, $n); $i += 8 + $n }
}
Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Text;
using System.Collections.Generic;
using System.Security.Cryptography;
public static class S12Pub
{
    static string Sha1(byte[] b)
    {
        using (SHA1 s = SHA1.Create()) return BitConverter.ToString(s.ComputeHash(b)).Replace("-", "").ToLower();
    }
    static byte[] ReadAt(string p, long off, int size)
    {
        using (FileStream f = new FileStream(p, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
        {
            f.Seek(off, SeekOrigin.Begin);
            byte[] b = new byte[size]; int n = 0;
            while (n < size) { int r = f.Read(b, n, size - n); if (r <= 0) throw new Exception("읽기 실패: " + p); n += r; }
            return b;
        }
    }
    static uint[] Toc(string p)
    {
        if (!File.Exists(p)) throw new Exception("게임 파일이 없습니다: " + Path.GetFileName(p));
        byte[] h = ReadAt(p, 0, 16);
        if (Encoding.ASCII.GetString(h, 0, 4) != "LINK") throw new Exception("묶음 형식이 아닙니다: " + Path.GetFileName(p));
        int n = (int)BitConverter.ToUInt32(h, 4);
        byte[] t = ReadAt(p, 16, 8 * n);
        uint[] r = new uint[2 * n];
        for (int i = 0; i < 2 * n; i++) r[i] = BitConverter.ToUInt32(t, 4 * i);
        return r;
    }
    static byte[] Entry(string p, int idx)
    {
        uint[] t = Toc(p);
        if (2 * idx + 1 >= t.Length) throw new Exception("목차 범위 밖: " + Path.GetFileName(p) + " #" + idx);
        return ReadAt(p, t[2 * idx], (int)t[2 * idx + 1]);
    }
    // 묶음 목차에서 크기와 SHA1 이 같은 항목을 찾는다
    static byte[] Find(string p, int size, string sha1)
    {
        uint[] t = Toc(p);
        for (int i = 0; i < t.Length / 2; i++)
        {
            if (t[2 * i + 1] != (uint)size) continue;
            byte[] b = ReadAt(p, t[2 * i], size);
            if (Sha1(b) == sha1) return b;
        }
        throw new Exception("게임의 원본 맵 파일을 찾지 못했습니다: " + Path.GetFileName(p) + " (" + size + "바이트) — 와룡패치 기준 원본이 아니거나 다른 패치가 적용돼 있습니다.");
    }
    static byte[] Unpack(byte[] b)
    {
        int size = (int)BitConverter.ToUInt32(b, 8), o = 0, i = 16;
        byte[] d = new byte[size];
        while (true)
        {
            int c = b[i++];
            if (c == 0) break;
            if ((c & 0x80) != 0)
            {
                int dist = (((c & 7) << 8) | b[i++]) + 1, n = ((c >> 3) & 15) + 3;
                for (int k = 0; k < n; k++) { d[o] = d[o - dist]; o++; }
            }
            else if ((c & 0x40) != 0)
            {
                int n = (((c & 0x3f) << 8) | b[i]) + 4; byte v = b[i + 1]; i += 2;
                for (int k = 0; k < n; k++) d[o++] = v;
            }
            else { Buffer.BlockCopy(b, i, d, o, c); o += c; i += c; }
        }
        if (o != size) throw new Exception("스프라이트 파일 해제 실패");
        return d;
    }
    static void Flush(MemoryStream o, List<byte> lit)
    {
        for (int k = 0; k < lit.Count; k += 63)
        {
            int c = Math.Min(63, lit.Count - k);
            o.WriteByte((byte)c);
            for (int j = 0; j < c; j++) o.WriteByte(lit[k + j]);
        }
        lit.Clear();
    }
    // 같은 값이 4개 이상 이어지면 반복 표시, 나머지는 글자 그대로 (개인판과 같은 방식)
    static byte[] PackRle(byte[] d)
    {
        MemoryStream o = new MemoryStream();
        o.Write(new byte[] { 0x4c, 0x5a, 0x50, 0x32 }, 0, 4);
        o.Write(BitConverter.GetBytes(1.01f), 0, 4);
        o.Write(BitConverter.GetBytes((uint)d.Length), 0, 4);
        o.Write(new byte[4], 0, 4);
        List<byte> lit = new List<byte>();
        int i = 0;
        while (i < d.Length)
        {
            int s = i; byte v = d[i];
            while (i < d.Length && d[i] == v) i++;
            int n = i - s;
            if (n < 4) { for (int j = 0; j < n; j++) lit.Add(v); continue; }
            Flush(o, lit);
            while (n >= 4)
            {
                int m = Math.Min(n, 0x3fff + 4);
                int rem = n - m;
                if (rem >= 1 && rem <= 3) m = (n - 4 >= 4) ? n - 4 : m;
                o.WriteByte((byte)(0x40 | ((m - 4) >> 8)));
                o.WriteByte((byte)((m - 4) & 255));
                o.WriteByte(v);
                n -= m;
            }
            for (int j = 0; j < n; j++) lit.Add(v);
        }
        Flush(o, lit);
        o.WriteByte(0);
        byte[] r = o.ToArray();
        Buffer.BlockCopy(BitConverter.GetBytes((uint)(r.Length - 16)), 0, r, 12, 4);
        return r;
    }
    static List<int[]>[] Images(byte[] u)
    {
        List<int[]> C = new List<int[]>(), D = new List<int[]>();
        int n = (int)BitConverter.ToUInt32(u, 0), o = 4;
        for (int i = 0; i < n; i++)
        {
            int w = (int)BitConverter.ToUInt32(u, o), h = (int)BitConverter.ToUInt32(u, o + 4);
            C.Add(new int[] { o, 8 + w * h * 4 }); o += 8 + w * h * 4;
        }
        while (o < u.Length)
        {
            int w = (int)BitConverter.ToUInt32(u, o), h = (int)BitConverter.ToUInt32(u, o + 4);
            D.Add(new int[] { o, 8 + w * h * 4 }); o += 8 + w * h * 4;
        }
        return new List<int[]>[] { C, D };
    }
    // 대전맵 스프라이트: 원래 맵 그림 + 다른 도시 맵 그림(깊이값 이동 포함) + 글자 그대로를 이어 붙여 새 파일을 만든다
    public static byte[] Mix(string game, byte[] origLzp, byte[] r)
    {
        if (Encoding.ASCII.GetString(r, 0, 4) != "MIX1") throw new Exception("조립법 파일 형식이 아닙니다");
        int i = 4;
        List<byte[]> src = new List<byte[]>();
        src.Add(Unpack(origLzp));
        int ns = (int)BitConverter.ToUInt32(r, i); i += 4;
        for (int k = 0; k < ns; k++)
        {
            int nl = r[i++];
            string arc = Encoding.ASCII.GetString(r, i, nl); i += nl;
            int idx = (int)BitConverter.ToUInt32(r, i); i += 4;
            string want = BitConverter.ToString(r, i, 20).Replace("-", "").ToLower(); i += 20;
            byte[] raw = Entry(Path.Combine(game, arc), idx);
            if (Sha1(raw) != want) throw new Exception("게임의 원본 맵 그림이 기준과 다릅니다: " + arc + " #" + idx);
            src.Add(Unpack(raw));
        }
        List<List<int[]>[]> tabs = new List<List<int[]>[]>();
        foreach (byte[] u in src) tabs.Add(Images(u));
        uint nC = BitConverter.ToUInt32(r, i); int nI = (int)BitConverter.ToUInt32(r, i + 4); i += 8;
        MemoryStream m = new MemoryStream();
        m.Write(BitConverter.GetBytes(nC), 0, 4);
        for (int k = 0; k < nI; k++)
        {
            int op = r[i++];
            if (op == 0)
            {
                int n = (int)BitConverter.ToUInt32(r, i); i += 4;
                m.Write(r, i, n); i += n;
            }
            else if (op == 1)
            {
                int s = r[i], kind = r[i + 1]; int idx = (int)BitConverter.ToUInt32(r, i + 2); i += 6;
                int[] t = tabs[s][kind][idx];
                m.Write(src[s], t[0], t[1]);
            }
            else if (op == 2)
            {
                int s = r[i]; int idx = (int)BitConverter.ToUInt32(r, i + 1); int dz = BitConverter.ToInt32(r, i + 5); i += 9;
                int[] t = tabs[s][1][idx];
                byte[] seg = new byte[t[1]];
                Buffer.BlockCopy(src[s], t[0], seg, 0, t[1]);
                for (int q = 8; q < seg.Length; q += 4)
                {
                    uint v = BitConverter.ToUInt32(seg, q);
                    if (v == 0) continue;
                    long lo = (long)(v & 0xFFFFFF) + dz;
                    if (lo < 0) lo = 0; if (lo > 0xFFFFFF) lo = 0xFFFFFF;
                    v = (v & 0xFF000000u) | (uint)lo;
                    Buffer.BlockCopy(BitConverter.GetBytes(v), 0, seg, q, 4);
                }
                m.Write(seg, 0, seg.Length);
            }
            else throw new Exception("조립법 파일이 손상됐습니다");
        }
        return PackRle(m.ToArray());
    }
    static void ApplyRuns(byte[] b, byte[] r)
    {
        int i = 0;
        while (i < r.Length)
        {
            int o = (int)BitConverter.ToUInt32(r, i), n = (int)BitConverter.ToUInt32(r, i + 4);
            Buffer.BlockCopy(r, i + 8, b, o, n); i += 8 + n;
        }
    }
    static byte[] LzpAppend(byte[] b, byte[] tail)
    {
        int i = 16;
        while (true)
        {
            byte c = b[i];
            if (c == 0) break;
            i += (c & 0x80) != 0 ? 2 : (c & 0x40) != 0 ? 3 : 1 + c;
        }
        MemoryStream m = new MemoryStream();
        m.Write(b, 0, i);
        for (int k = 0; k < tail.Length; k += 63)
        {
            int n = Math.Min(63, tail.Length - k);
            m.WriteByte((byte)n);
            m.Write(tail, k, n);
        }
        m.WriteByte(0);
        byte[] o = m.ToArray();
        uint usize = BitConverter.ToUInt32(b, 8) + (uint)tail.Length;
        Buffer.BlockCopy(BitConverter.GetBytes(usize), 0, o, 8, 4);
        Buffer.BlockCopy(BitConverter.GetBytes((uint)(o.Length - 16)), 0, o, 12, 4);
        return o;
    }
    // 진양 전용 파일·대전맵 미리보기 그림을 담은 resfiles_newmap.bin 을 게임 원본에서 조립한다
    public static byte[] Newmap(string game, string data)
    {
        int N = 0, LEN = 0;
        List<string[]> ents = new List<string[]>();
        foreach (string line in File.ReadAllLines(Path.Combine(data, "newmap.txt")))
        {
            string[] f = line.Split('\t');
            if (f[0] == "N") N = int.Parse(f[1]);
            else if (f[0] == "LEN") LEN = int.Parse(f[1]);
            else if (f[0] == "E") ents.Add(f);
        }
        byte[] o = new byte[LEN];
        Buffer.BlockCopy(Encoding.ASCII.GetBytes("LINK"), 0, o, 0, 4);
        Buffer.BlockCopy(BitConverter.GetBytes((uint)N), 0, o, 4, 4);
        Buffer.BlockCopy(BitConverter.GetBytes((uint)1), 0, o, 8, 4);
        for (int k = 0; k < N; k++) Buffer.BlockCopy(BitConverter.GetBytes((uint)LEN), 0, o, 16 + 8 * k, 4);
        foreach (string[] e in ents)
        {
            int k = int.Parse(e[1]), off = int.Parse(e[2]);
            byte[] b;
            if (e[3] == "run")
            {
                b = Find(Path.Combine(game, e[4]), int.Parse(e[5]), e[6]);
                ApplyRuns(b, File.ReadAllBytes(Path.Combine(data, e[7])));
            }
            else if (e[3] == "file") b = File.ReadAllBytes(Path.Combine(data, e[4]));
            else if (e[3] == "lzpapp")
            {
                byte[] raw = Entry(Path.Combine(game, e[4]), int.Parse(e[5]));
                if (Sha1(raw) != e[6]) throw new Exception("게임의 원본 맵 그림이 기준과 다릅니다: " + e[4] + " #" + e[5]);
                b = LzpAppend(raw, File.ReadAllBytes(Path.Combine(data, e[7])));
            }
            else throw new Exception("newmap.txt 가 손상됐습니다");
            if (off + b.Length > LEN) throw new Exception("newmap.txt 가 손상됐습니다");
            Buffer.BlockCopy(b, 0, o, off, b.Length);
            Buffer.BlockCopy(BitConverter.GetBytes((uint)off), 0, o, 16 + 8 * k, 4);
            Buffer.BlockCopy(BitConverter.GetBytes((uint)b.Length), 0, o, 16 + 8 * k + 4, 4);
        }
        return o;
    }
}

'@
if (Get-Process | Where-Object { $_.ProcessName -like 'San12*' }) { throw '게임이 실행 중입니다. 게임을 끄고 다시 실행해 주세요.' }
$old = '와룡패치 기준 원본이 아니거나, 다른 맵 패치(예: SRX님 맵 패치)나 이 패치의 다른 판이 적용돼 있습니다. 그 패치를 먼저 되돌려 주세요.'

# 1) 검사 — 아무것도 쓰기 전에 전부 확인
foreach ($m in $must) {
  $p = Join-Path $game $m.arc; if (-not (Test-Path $p)) { throw "$($m.arc) 파일이 없습니다 (파워업키트·와룡패치가 설치돼 있어야 합니다)" }
  $t = TocOf $p $m.idx
  if ($t[0] -ne $m.off -or $t[1] -ne $m.size -or (HashOf (ReadAt $p $t[0] $t[1])) -ne $m.orig) { throw "$($m.name) 이(가) 원본이 아닙니다. $old" }
}
Write-Host '확인 진양 공유 파일 5곳 원본'
$plan = @()
foreach ($it in $items) {
  $p = Join-Path $game $it.arc; if (-not (Test-Path $p)) { throw "$($it.arc) 파일이 없습니다" }
  $t = TocOf $p $it.idx; $st = $null
  $offOk = ($it.off -lt 0) -or ($t[0] -eq $it.off)
  if ($offOk -and $t[1] -eq $it.size -and (HashOf (ReadAt $p $t[0] $t[1])) -eq $it.orig) { $st = 'orig' }
  elseif ($it.mode -ne 'append' -and $offOk -and $t[1] -eq $it.size -and (HashOf (ReadAt $p $t[0] $t[1])) -eq $it.new) { $st = 'new' }
  elseif ($it.mode -eq 'append' -and $t[1] -eq $it.newsize -and (HashOf (ReadAt $p $t[0] $t[1])) -eq $it.new) { $st = 'new' }
  if (-not $st) { throw "$($it.name): 게임 파일 내용이 예상과 다릅니다. $old" }
  if ((HashOf ([System.IO.File]::ReadAllBytes((Join-Path $data $it.file)))) -ne $it.filesha) { throw "data\$($it.file) 파일이 손상됐습니다." }
  $built = $null
  if ($st -eq 'orig' -and $it.file -like '*.mix') {
    $ob0 = ReadAt $p $it.off $it.size
    $built = [S12Pub]::Mix($game, $ob0, [System.IO.File]::ReadAllBytes((Join-Path $data $it.file)))
    if ((HashOf $built) -ne $it.new) { throw "$($it.name): 조립 결과가 기준과 다릅니다." }
  }
  $plan += ,@{ it=$it; path=$p; toc=$t; state=$st; built=$built }
  Write-Host ("확인 [{0}] {1,-24} 현재: {2}" -f $it.grp, $it.name, $(if ($st -eq 'orig') {'원본'} else {'적용됨'}))
}
$eo = 0; $en = 0
foreach ($pt in $patches) {
  $cur = Hex (ReadAt $exe $pt[0] ($pt[1].Length/2))
  if ($cur -eq $pt[1]) { $eo++ } elseif ($cur -eq $pt[2]) { $en++ } else { throw ("실행 파일 0x{0:X} 자리 내용이 예상과 다릅니다(다른 판이거나 다른 패치가 적용됨)." -f $pt[0]) }
}
Write-Host "확인 실행파일 $($patches.Count)곳  원본 $eo / 적용됨 $en"
$arcPath = Join-Path $game $arcName
if (Test-Path $arcPath) {
  if ((HashOf ([System.IO.File]::ReadAllBytes($arcPath))) -ne $arcSha) { throw "$arcName 이(가) 이미 있는데 이 패치의 것이 아닙니다(다른 맵 패치가 적용돼 있음). 그 패치를 먼저 되돌려 주세요." }
}
$nmBytes = $null
if (-not $Restore) {
  Write-Host "조립 $arcName (내 게임의 원본 파일에서 만드는 중...)"
  $nmBytes = [S12Pub]::Newmap($game, $data)
  if ((HashOf $nmBytes) -ne $arcSha) { throw "$arcName 조립 결과가 기준과 다릅니다." }
}

if (-not $Restore) {
  New-Item -ItemType Directory -Force -Path $bak | Out-Null
  foreach ($p in $plan) {
    $it = $p.it
    if ($p.state -eq 'new') { Write-Host "건너뜀 $($it.name) (이미 적용됨)"; continue }
    $at = $(if ($it.mode -eq 'append') { $it.off } else { $p.toc[0] })
    $ob = ReadAt $p.path $at $it.size
    $bf = Join-Path $bak ($it.name + '.orig')
    if (-not (Test-Path $bf)) { [System.IO.File]::WriteAllBytes($bf, $ob) }
    if ((HashOf ([System.IO.File]::ReadAllBytes($bf))) -ne $it.orig) { throw "백업 $bf 이 원본과 다릅니다." }
    if ($p.built) { $nb = $p.built } else { $nb = [System.IO.File]::ReadAllBytes((Join-Path $data $it.file)) }
    if ($it.mode -eq 'runs') { ApplyRuns $ob $nb; $nb = $ob; if ((HashOf $nb) -ne $it.new) { throw "$($it.name) 결과 확인 실패" } }
    if ($it.mode -ne 'append') {
      WriteAt $p.path $at $nb
      if ((HashOf (ReadAt $p.path $at $it.size)) -ne $it.new) { throw "$($it.name) 쓰기 확인 실패" }
    } else {
      $len = (Get-Item $p.path).Length
      Set-Content -Path (Join-Path $bak ($it.name + '.len')) -Value $len -Encoding ASCII
      $newOff = [long]([Math]::Ceiling(($len + 4) / 16.0) * 16)
      if ($newOff + $nb.Length -gt [uint32]::MaxValue) { throw "묶음이 너무 큽니다: $($it.arc)" }
      $fs = [System.IO.File]::Open($p.path, 'Open', 'ReadWrite', 'None')
      try { $fs.SetLength($newOff + $nb.Length + 4); $null = $fs.Seek($newOff, 'Begin'); $fs.Write($nb, 0, $nb.Length); $fs.Flush() } finally { $fs.Close() }
      SetToc $p.path $it.idx $newOff $nb.Length
      $t = TocOf $p.path $it.idx
      if ($t[0] -ne $newOff -or $t[1] -ne $nb.Length -or (HashOf (ReadAt $p.path $t[0] $t[1])) -ne $it.new) { throw "$($it.name) 쓰기 확인 실패" }
    }
    Write-Host "적용 $($it.name)"
  }
  if (Test-Path $arcPath) { Set-ItemProperty -LiteralPath $arcPath -Name IsReadOnly -Value $false }
  [System.IO.File]::WriteAllBytes($arcPath, $nmBytes); Write-Host "적용 $arcName"
  $eb = Join-Path $bak ($exeName + '.before'); if (-not (Test-Path $eb)) { Copy-Item $exe $eb }
  foreach ($pt in $patches) { WriteAt $exe $pt[0] (FromHex $pt[2]) }
  foreach ($pt in $patches) { if ((Hex (ReadAt $exe $pt[0] ($pt[2].Length/2))) -ne $pt[2]) { throw '실행 파일 쓰기 확인 실패' } }
  Write-Host "적용 실행파일 $($patches.Count)곳"
  Write-Host ''; Write-Host '적용 완료.' -ForegroundColor Green
} else {
  # 되돌리기 전 검사 — 백업이 하나라도 없거나 틀리면 아무것도 쓰지 않고 멈춤 (반만 되돌아가는 것을 막음)
  $miss = @()
  foreach ($p in $plan) {
    $it = $p.it
    if ($p.state -eq 'orig') { continue }
    if ($it.mode -ne 'append') {
      $bf = Join-Path $bak ($it.name + '.orig')
      if (-not (Test-Path $bf)) { $miss += $bf; continue }
      if ((HashOf ([System.IO.File]::ReadAllBytes($bf))) -ne $it.orig) { throw "백업 $bf 이 원본과 다릅니다. 아무것도 바꾸지 않았습니다." }
    } else {
      $lf = Join-Path $bak ($it.name + '.len')
      if (-not (Test-Path $lf)) { $miss += $lf; continue }
      $len = 0L
      if (-not [long]::TryParse((Get-Content $lf -Raw).Trim(), [ref]$len)) { throw "원래 길이 기록이 잘못됐습니다: $lf. 아무것도 바꾸지 않았습니다." }
      if ($p.toc[0] -lt $len) { throw "$($it.name): 붙인 위치가 원래 길이보다 앞입니다. 아무것도 바꾸지 않았습니다." }
    }
  }
  if ($miss.Count -gt 0) {
    throw ("되돌리는 데 필요한 백업이 이 폴더의 backup 에 없습니다 ($($miss.Count)개, 예: $($miss[0])). " +
           '아무것도 바꾸지 않았습니다. 패치를 처음 적용한 폴더(backup 폴더가 있는 곳)의 되돌리기.bat 을 실행해 주세요.')
  }
  Write-Host '확인 되돌리기에 필요한 백업'
  foreach ($pt in $patches) { WriteAt $exe $pt[0] (FromHex $pt[1]) }; Write-Host '되돌림 실행파일'
  if (Test-Path $arcPath) { Set-ItemProperty -LiteralPath $arcPath -Name IsReadOnly -Value $false; Remove-Item -LiteralPath $arcPath -Force; Write-Host "삭제 $arcName" }
  [array]::Reverse($plan)
  foreach ($p in $plan) {
    $it = $p.it
    if ($p.state -eq 'orig') { continue }
    if ($it.mode -ne 'append') {
      $bf = Join-Path $bak ($it.name + '.orig')
      if (-not (Test-Path $bf)) { throw "백업 파일이 없습니다: $bf" }
      $ob = [System.IO.File]::ReadAllBytes($bf)
      if ((HashOf $ob) -ne $it.orig) { throw "백업 $bf 이 원본과 다릅니다." }
      WriteAt $p.path $p.toc[0] $ob
      if ((HashOf (ReadAt $p.path $p.toc[0] $it.size)) -ne $it.orig) { throw "$($it.name) 되돌리기 확인 실패" }
    } else {
      $lf = Join-Path $bak ($it.name + '.len')
      if (-not (Test-Path $lf)) { throw "원래 길이 기록이 없습니다: $lf" }
      $len = [long](Get-Content $lf -Raw).Trim()
      if ($p.toc[0] -lt $len) { throw "$($it.name): 붙인 위치가 원래 길이보다 앞입니다." }
      SetToc $p.path $it.idx $it.off $it.size
      $fs = [System.IO.File]::Open($p.path, 'Open', 'ReadWrite', 'None')
      try { if ($fs.Length -gt $len) { $fs.SetLength($len) } } finally { $fs.Close() }
      $t = TocOf $p.path $it.idx
      if ($t[0] -ne $it.off -or $t[1] -ne $it.size -or (HashOf (ReadAt $p.path $it.off $it.size)) -ne $it.orig) { throw "$($it.name) 되돌리기 확인 실패" }
    }
    Write-Host "되돌림 $($it.name)"
  }
  Write-Host ''; Write-Host '되돌리기 완료.' -ForegroundColor Green
}
try { Stop-Transcript | Out-Null } catch {}
