# MyWindowWidget

반투명 다크 브라운 톤의 미니멀 Rainmeter 위젯 모음입니다.

| 위젯 | 내용 |
|---|---|
| **Clock** | 큰 `HH:mm` 시계와 초, 옆에 현재 위치의 날씨(아이콘·기온·날씨·지역). 오른쪽 위 **설정** 버튼으로 카드가 설정 화면으로 바뀜 |
| **System** | CPU·GPU 사용률 + 최근 60초 그래프, RAM 사용량(GB·%) + 바, 드라이브 사용률 + 남은 용량. 80% 이상이면 경고색 |
| **Network** | 다운로드/업로드 속도(단위 자동), 그래프, 오늘 누적 전송량 |
| **Music** | Spotify 지금 재생 중: 앨범 아트, 제목/아티스트, 진행 바, 재생 컨트롤. 접으면 Clock과 같은 높이, 펼치면 큰 커버와 전체 컨트롤 |
| **Calendar** | 구글 캘린더 월 달력 + 다가오는 일정 5개 |
| **Tasks** | 구글 할 일(Google Tasks) 목록. 마감일 순 정렬, 위젯에서 바로 추가·완료, 동기화 버튼과 마지막 동기화 시각. 목록 3개까지 한 카드에 나눠 표시 |
| **Memo** | 바탕화면 메모장. 여러 메모(.md / .txt) 전환, 줄 단위로 바로 쓰고 고치기, Markdown / 텍스트 보기 전환, 다른 앱으로 열기, 백업 폴더 |

모든 위젯은 따로 켜고 끄고 옮길 수 있습니다.

- 요구 사항: Windows 10/11, Rainmeter 4.5 이상

---

## 설치

1. `MyWindowWidget_<버전>.rmskin`을 더블클릭합니다.
2. Rainmeter 설치 창에서 **Install**을 누릅니다.
   - 위젯이 쓰는 **WebNowPlaying 플러그인**도 함께 설치됩니다.
   - 이전 버전을 다시 설치할 때 기존 폴더는 `Skins\@Backup`으로 옮겨집니다.
   - 내가 넣어 둔 값(iCal 주소, `Variables.inc` 설정)은 새 버전에 그대로 옮겨집니다.
3. 설치가 끝나면 Clock이 바로 뜹니다. 나머지 위젯은 이렇게 켭니다:
   - Clock 카드의 **설정** 버튼 → **Widgets**에서 원하는 위젯의 스위치를 켜기
   - 작업 표시줄 트레이의 Rainmeter 아이콘 → **MyWindowWidget** → 원하는 위젯(`System.ini` 등) 클릭
   - 또는 Rainmeter **관리(Manage)** 창 → `MyWindowWidget` 폴더 → 위젯 선택 → **Load**

위젯은 드래그해서 옮길 수 있고, 위치는 자동 저장됩니다.

---

## 시계와 날씨 (Clock)

시계 오른쪽에 **지금 있는 곳의 날씨**가 표시됩니다: 날씨 아이콘, 기온, 날씨(`Light rain` 등)와 지역 이름(`명동` 등).

- **위치**: Windows 위치 서비스에서 가져옵니다(Wi-Fi 기반, 수백 m 정도의 정확도).
  - Windows **설정 → 개인 정보 및 보안 → 위치**에서 **위치 서비스**와 **데스크톱 앱이 위치에 액세스하도록 허용**이 켜져 있어야 합니다.
  - 꺼져 있으면 `Location off`가 표시됩니다. 위치 서비스를 켜기 싫으면 `Variables.inc`에 좌표를 직접 넣으세요(`WeatherLatitude`, `WeatherLongitude`, 아래 표).
  - 좌표는 소수 둘째 자리(약 1 km)로 반올림한 뒤 바깥으로 보냅니다.
- **날씨**: [Open-Meteo](https://open-meteo.com/)(키 필요 없음)에서 30분마다 받습니다(`WeatherRefreshSeconds`). 날씨를 클릭하면 바로 다시 받습니다.
- **지역 이름**: [BigDataCloud](https://www.bigdatacloud.com/free-api/free-reverse-geocode-to-city-api)의 무료 역지오코딩으로 찾습니다. 위치가 바뀌었을 때만 묻습니다.
  - 언어는 Windows 지역 형식을 따릅니다(한국어면 `명동`, 영어면 `Myeong-dong`). `WeatherLanguage`로 바꿀 수 있습니다.
  - `WeatherPlace`에 이름을 직접 넣으면 그 이름을 쓰고 역지오코딩은 하지 않습니다.
- 날씨에 마우스를 올리면 체감 온도, 최고/최저, 습도, 바람, 전체 지역 이름, 갱신 시각이 나옵니다.
- 인터넷이 끊기면 마지막 날씨를 그대로 보여줍니다(툴팁에 실패 이유).

---

## 구글 캘린더 연결 (Calendar)

Calendar는 구글 캘린더의 **"iCal 형식의 비공개 주소"**를 읽어 표시합니다. 읽기 전용이라 위젯에서 일정을 추가하거나 수정할 수는 없습니다.

### 1. 주소 복사

1. 웹에서 [Google Calendar](https://calendar.google.com) → 오른쪽 위 ⚙ **설정**
2. 왼쪽 **내 캘린더의 설정**에서 표시할 캘린더 클릭
3. **캘린더 통합** → **iCal 형식의 비공개 주소** 복사
   - 바로 위의 "iCal 형식의 공개 주소"가 아닙니다. 비공개 주소에는 보통 `private-`가 들어 있습니다.

### 2. `Secrets.inc`에 붙여넣기

`문서\Rainmeter\Skins\MyWindowWidget\@Resources\Secrets.inc`를 메모장으로 열고 `=` 뒤에 붙여넣습니다.

```ini
[Variables]
ICalUrl1=https://calendar.google.com/calendar/ical/.../basic.ics
ICalUrl2=
ICalUrl3=
ICalUrl4=
```

- 캘린더는 최대 4개까지 넣을 수 있고, 캘린더마다 점 색이 다릅니다.
- 쓰지 않는 칸은 비워 두세요. 빈 칸은 아예 요청하지 않습니다.

저장한 뒤 Calendar 위젯을 우클릭 → **스킨 새로고침(Refresh skin)** 하면 바로 반영됩니다.

> ⚠️ **이 주소는 비밀번호와 같습니다.** 주소를 아는 사람은 누구나 캘린더 내용을 볼 수 있습니다. 스크린샷, 채팅, 깃허브 등 어디에도 올리지 마세요.
> 실수로 공개됐다면 같은 화면의 **재설정**으로 주소를 바꾸고 새 주소를 다시 넣으면 됩니다.

### 사용법

- **월 제목** 클릭: 오늘로 돌아가기
- **‹ ›**: 이전 / 다음 달
- **날짜** 클릭: 아래 목록이 그날 일정으로 바뀜. 같은 날짜나 **UPCOMING** 제목을 다시 누르면 원래대로 돌아갑니다.
- 일정은 15분마다 다시 받아옵니다(`Variables.inc`의 `ICalRefreshSeconds`).
- 인터넷이 끊기면 마지막으로 받은 일정을 보여주고, 목록 오른쪽 위에 `offline`이 표시됩니다.
  - 주소가 틀렸거나 재설정된 경우에도 `offline`이 표시됩니다.

---

## 음악 (Music) — Spotify

**WebNowPlaying** 플러그인(v3)이 Windows의 미디어 정보를 읽기 때문에 **데스크톱 Spotify 앱만 켜져 있으면 별도 설정이 필요 없습니다.** 브라우저 확장이나 Spicetify를 설치할 필요가 없습니다.

- 오른쪽 위 **⌄ / ⌃** 버튼으로 카드를 접고 펼칩니다. 상태는 새로고침해도 유지됩니다.
  - **접었을 때**: Clock 카드와 높이가 같아서 Clock 옆에 나란히 둘 수 있습니다. 커버, 제목·아티스트, 이전 / 재생 / 다음, 진행 바.
  - **펼쳤을 때**: 큰 커버, 제목 / 아티스트 / 앨범, 재생 시간, 진행 바, 셔플 / 이전 / 재생 / 다음 / 반복.
    - 아래 카드를 덮기 때문에, 펼쳐 있는 동안은 **항상 위**(Topmost)로 표시됩니다. 접으면 원래 위치 설정으로 돌아갑니다.
- **앨범 아트** 클릭: Spotify 열기
- **진행 바** 클릭: 그 위치로 이동(탐색)
- 이전 / 재생·일시정지 / 다음 / 셔플 / 반복 버튼(셔플·반복은 펼친 화면에만)
  - 셔플·반복은 켜지면 앰버색이 되고, 한 곡 반복이면 아이콘에 `1`이 표시됩니다.
- 아무것도 재생하지 않으면 "Nothing playing"과 흐린 컨트롤이 표시됩니다.
- 카드 위 마우스 휠로 볼륨 조절을 시도하지만, 대부분의 데스크톱 플레이어(Spotify 포함)는 이 기능을 지원하지 않습니다.

Spotify 외에 Windows 미디어 정보를 제공하는 다른 플레이어도 표시될 수 있습니다.

---

## 구글 할 일 연결 (Tasks)

Tasks 카드는 Google Tasks의 할 일 목록을 보여주고, 카드에서 바로 **추가**하고 **완료**할 수 있습니다.
카드는 하나(`Tasks`)이고, 높이는 Calendar 카드와 같습니다. 내 목록을 모두 이 카드에 나눠서 보여줍니다.

> **API 키로는 연결할 수 없습니다.** Google Tasks API는 개인 데이터라 OAuth 2.0 로그인만 받습니다.
> 그래서 아래처럼 **처음 한 번만** 내 구글 계정으로 로그인하는 과정이 필요합니다. 이 과정은 직접 해야 합니다.

### 1. Google Cloud에서 OAuth 클라이언트 만들기 (한 번만)

1. [Google Cloud Console](https://console.cloud.google.com/)에 로그인하고, 위쪽 프로젝트 선택 → **새 프로젝트**(이름 예: `MyWindowWidget`).
2. **API 및 서비스 → 라이브러리**에서 **Google Tasks API**를 찾아 **사용**을 누릅니다.
3. **Google Auth Platform**(이전 이름: OAuth 동의 화면)에서 앱 정보를 만듭니다.
   - 사용자 유형: **외부(External)**, 앱 이름·이메일은 아무렇게나(나만 씀).
   - **대상(Audience)**에서 **앱 게시(Publish app)** 를 눌러 상태를 **프로덕션(In production)** 으로 바꿉니다.
     - "테스트(Testing)" 상태로 두면 **7일마다 로그인이 만료**됩니다(구글 정책).
     - 검수(verification)는 받지 않아도 됩니다. 로그인할 때 "확인되지 않은 앱" 경고가 한 번 뜰 뿐입니다.
4. **클라이언트(Clients) → 클라이언트 만들기** → 애플리케이션 유형 **데스크톱 앱(Desktop app)** → 만들기.
5. 만든 클라이언트의 **JSON 다운로드**를 누릅니다(`client_secret_....json`).

### 2. 로그인 (한 번만)

PowerShell 창을 열고 아래를 실행합니다(JSON 경로는 받은 파일로 바꿔 주세요).

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Documents\Rainmeter\Skins\MyWindowWidget\@Resources\Scripts\GTasks.ps1" -Action setup -ClientSecretFile "$env:USERPROFILE\Downloads\client_secret_XXXX.json"
```

1. 브라우저에 구글 로그인 창이 뜨면 할 일을 쓰는 계정으로 로그인합니다.
2. "Google에서 확인하지 않은 앱" 화면이 나오면 **고급 → (앱 이름)(으)로 이동** → **계속**을 누릅니다. 내가 만든 앱이라 괜찮습니다.
3. 권한 요청(할 일 보기·수정)을 **허용**하면, 콘솔에 `Connected.`와 내 목록 이름이 표시됩니다.
4. 이제 **다운로드한 JSON 파일은 지워도 됩니다.**

로그인 정보(클라이언트 ID·비밀, refresh token)는 **Windows DPAPI로 암호화**해서 `%LOCALAPPDATA%\MyWindowWidget\GoogleTasks\`에 저장합니다.
현재 Windows 사용자만 풀 수 있고, 스킨 폴더·패키지·git에는 들어가지 않습니다.

**연결 해제**: 아래를 실행하면 구글에서 권한을 취소하고 저장된 정보와 캐시를 지웁니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Documents\Rainmeter\Skins\MyWindowWidget\@Resources\Scripts\GTasks.ps1" -Action signout
```

### 사용법

- 카드 켜기: Rainmeter 관리 창 → `MyWindowWidget\Tasks` → `Tasks.ini` → **Load**
- 목록 수에 따라 카드를 같은 크기의 구역으로 나눕니다.
  - 목록 1개: 카드 전체 / 2개: 2등분 / 3개: 3등분
  - 4개 이상: 3등분한 채로 위쪽 **‹ ›**로 넘겨 봅니다(`1/2`처럼 쪽 번호 표시). 마지막 쪽은 마지막 목록 3개를 보여줍니다.
- 할 일은 **마감일 순**(빠른 날짜가 위, 마감일 없는 할 일은 맨 아래)입니다. 하위 할 일은 상위 할 일 아래에 들여써서, 같은 방식으로 정렬합니다.
- 위쪽 오른쪽의 **⟳**(또는 **TASKS** 제목) 클릭: 지금 동기화
  - 그 왼쪽에 마지막 동기화 시각이 `Updated 5m ago`처럼 표시됩니다(마우스를 올리면 정확한 시각). 동기화 중에는 `Syncing…`
- **○** 클릭: 완료 처리(마우스를 올리면 체크 표시)
- 목록 이름 오른쪽 **+**: 그 목록에 추가. 입력창에 제목을 쓰고 **Enter**(취소는 Esc 또는 바깥 클릭). 마감일이 없으니 마감일 있는 할 일 다음에 표시됩니다.
- 마감일은 오른쪽에 `Today`, `Tomorrow`, `Nov 20`처럼 표시되고, 지난 날짜는 경고색입니다.
- 구역에 다 들어가지 않으면 목록 이름 옆에 `+N more`가 표시됩니다.
- 5분마다 다시 받아옵니다(`Variables.inc`의 `TasksRefreshSeconds`).
- 인터넷이 끊기면 마지막 목록을 그대로 보여주고 위쪽에 `Offline`이 표시됩니다.
- 카드에 "Sign-in expired"가 뜨면 위의 **2. 로그인**을 다시 실행하세요(동의 화면이 "테스트" 상태였거나, 구글 계정에서 권한을 취소한 경우).

---

## 메모장 (Memo)

바탕화면에 늘 떠 있는 메모장입니다. 메모는 보통의 `.md` / `.txt` 파일이라 다른 앱에서도 그대로 열고 고칠 수 있습니다.

- 카드 켜기: Clock 설정 화면 → **Widgets** → **Memo**, 또는 관리 창 → `MyWindowWidget\Memo` → `Memo.ini` → **Load**
- 메모 파일은 기본으로 `@Resources\Memos`에 저장됩니다. 카드의 설정에서 다른 폴더로 바꿀 수 있습니다.

### 사용법

위쪽 줄 (왼쪽부터):

- **≡**: 메모 목록(최근에 고친 순). 이름을 누르면 그 메모로 바뀝니다. 아래 **+ New memo**로 새 메모.
- **메모 이름**: 누르면 이름 바꾸기. 확장자를 쓰지 않으면 `.md`가 붙습니다.
- **MD / TXT**: Markdown으로 보기 / 글자 그대로 보기. 파일은 바뀌지 않고, 메모마다 기억합니다(처음에는 확장자를 따름).
- **+**: 새 메모. 이름을 쓰고 Enter. 같은 이름이 있으면 그 메모를 엽니다.
- **↗**: 지금 메모를 다른 앱으로 열기. 기본은 Windows에서 `.md` / `.txt`에 연결된 앱이고, `Variables.inc`의 `MemoEditor`에 앱 경로를 넣으면 그 앱으로 엽니다.
- **슬라이더 아이콘**: 메모 설정.
  - **Solid background (100%)**: 이 카드만 불투명하게 그립니다(다른 카드는 Clock 설정의 Opacity 그대로). 바탕화면 때문에 글자가 잘 안 보일 때 켜세요.
  - 메모 폴더, 백업 폴더, 열기 앱.

본문:

- **줄 클릭**: 그 줄 고치기(Markdown 기호까지 원문 그대로 나옴). 다 지우고 Enter를 누르면 그 줄이 삭제됩니다.
- **+ Add a line**: 마지막 줄 바로 아래(빈 메모면 첫 줄)에 있습니다. 누르면 그 자리에서 맨 끝에 줄을 추가합니다. ≡ 목록의 **+ New memo**도 마지막 메모 아래에 있습니다.
- 저장 중(`Saving…`)이나 알림은 카드 오른쪽 아래에 잠깐 표시됩니다.
- 입력창에서 **Ctrl+Enter**는 줄바꿈입니다. Enter는 저장, Esc나 바깥 클릭은 취소입니다.
- **체크박스**(`- [ ]`) 클릭: 체크 / 해제
- **마우스 휠**: 스크롤
- 바꾼 내용은 바로 파일에 저장됩니다(저장 버튼 없음). 다른 앱에서 파일을 고치면 몇 초 안에 카드에 반영됩니다.

Markdown 보기에서 꾸며지는 것: `#` 제목(3단계), `-` 목록(들여쓰기), `- [ ]` / `- [x]` 체크박스, `**굵게**`, `>` 인용, `---` 구분선, ` ``` ` 코드 블록. 그 밖의 문법은 글자 그대로 보입니다.

### 백업

메모 설정의 **Backup folder → Change**로 폴더를 고르면 백업이 켜집니다. **Turn off**로 끕니다.

- 메모를 저장할 때 백업 폴더에 `이름_20261125-143000.md`처럼 날짜·시각을 붙인 사본을 만듭니다.
- 같은 메모는 **10분에 한 번까지**만 사본을 만들고, 메모마다 **최근 20개**만 남깁니다(`MemoBackupMinutes`, `MemoBackupKeep`).
- OneDrive나 Google Drive 폴더를 고르면 클라우드에도 백업됩니다.

### 알아 둘 점

- `.rmskin`을 다시 설치하면 설치기가 기존 위젯 폴더를 `Skins\@Backup`으로 옮깁니다. 기본 메모 폴더(`@Resources\Memos`)도 함께 옮겨지니, 메모는 그 안에서 찾을 수 있습니다. 걱정되면 메모 폴더를 위젯 밖(예: `문서\Memos`)으로 바꿔 두세요.
- 파일은 **UTF-8**(또는 UTF-16)이어야 합니다. 예전 ANSI(CP949) 파일은 읽기 전용으로 표시되니, 메모장에서 UTF-8로 다시 저장하세요.
- 메모 삭제는 위젯에서 할 수 없습니다(실수 방지). ≡ 목록에서 쓰지 않는 메모는 탐색기에서 지우세요(설정 → Memo folder → **Open**).
- 파일 이름에는 `\ / : * ? " < > | %`를 쓸 수 없습니다.

---

## 설정 바꾸기

### 설정 화면 (클릭으로)

**Clock** 카드 오른쪽 위의 **설정** 버튼을 누르면 카드가 설정 화면으로 바뀝니다. 아래 항목을 클릭으로 바꿀 수 있고, 모든 MyWindowWidget 위젯에 바로 반영됩니다. 오른쪽 위 **✕**를 누르면 시계로 돌아갑니다.
설정 화면은 아래 카드를 덮기 때문에, 열려 있는 동안은 **항상 위**(Topmost)로 표시되고 닫으면 원래대로 돌아갑니다.

- **Theme**: Brown / Slate / Forest / Mono / Christmas / Cafe / Sunset / Lofi
  - **Christmas**, **Cafe**, **Sunset**, **Lofi**는 색뿐 아니라 폰트와 카드 배경 그림까지 바꾸는 컨셉 테마입니다(아래 "컨셉 테마").
- **Opacity**: 카드 불투명도 70% / 85% / 100%
- **24-hour clock**: 24시간제 켜기·끄기
- **Show seconds**: 초 표시 켜기·끄기
- **Week starts on**: 달력 시작 요일 Mon / Sun
- **Temperature**: 날씨 기온 단위 °C / °F
- **Widgets**: System / Network / Music / Calendar / Tasks / Memo 켜기·끄기
  - 설정이 들어 있는 Clock은 끌 수 없습니다.
  - 껐다 켜도 위치는 그대로이고, 켜짐 상태는 Rainmeter가 기억합니다. 트레이 메뉴나 관리 창에서 바꿔도 스위치에 반영됩니다.

**Widgets**를 뺀 값은 `@Resources\Variables.inc`에 저장됩니다. 값을 바꾸면 위젯 전체가 새로고침되고, Clock 카드는 설정 화면 그대로 다시 열립니다. **Widgets** 스위치는 해당 위젯만 바로 켜고 끕니다.

### 직접 고치기

모든 설정은 `@Resources\Variables.inc`에 있습니다. 메모장으로 고친 뒤 위젯을 새로고침하세요. 전체를 한 번에 새로고침하려면 Rainmeter 관리 창 → **모두 새로고침(Refresh all)**을 누르면 됩니다.

| 변수 | 기본값 | 설명 |
|---|---|---|
| `Use24h` | `1` | `0` = 12시간제(AM/PM) |
| `ShowSeconds` | `1` | `0` = 초 숨김 |
| `UseBits` | `0` | `1` = 네트워크 속도를 비트(Mb/s)로 |
| `WarnThreshold` | `80` | CPU/GPU/RAM 경고색 기준(%) |
| `DiskWarnThreshold` | `90` | 드라이브 사용률 경고색 기준(%) |
| `SystemDrives` | `C:` | System에 표시할 드라이브(최대 4개, `C:\|D:`처럼 `\|`로 구분). 없는 드라이브는 자동으로 숨김 |
| `TempUnit` | `C` | 기온 단위 `C` / `F` |
| `WeatherRefreshSeconds` | `1800` | 날씨 갱신 간격(초, 최소 600) |
| `WeatherLatitude` / `WeatherLongitude` | (비움) | 날씨 위치 고정(예: `37.5665` / `126.978`). 비우면 Windows 위치 서비스 |
| `WeatherPlace` | (비움) | 표시할 지역 이름. 비우면 좌표로 찾음 |
| `WeatherLanguage` | (비움) | 지역 이름 언어(`ko`, `en` …). 비우면 Windows 지역 형식 |
| `WeekStart` | `Mon` | `Sun` = 일요일부터 시작 |
| `ICalRefreshSeconds` | `900` | 캘린더 갱신 간격(초) |
| `Theme` | `Brown` | 테마 파일 이름(`Themes\` 안) |
| `BgAlpha` | `217` | 카드 불투명도 0~255 (178 = 70%, 217 = 85%, 255 = 100%) |
| `SuiteScale` | `1` | 전체 크기 배율(예: `1.15`). 보통은 그대로 두세요. 단, 아래 "화면 배율이 100%가 아닐 때"처럼 DPI 재정의를 켰다면 Windows 배율 값(125% → `1.25`)으로 맞춥니다. |
| `CalendarScale` | `1.5` | Calendar만 다른 위젯보다 몇 배 크게 그릴지 |
| `CompactWidth` / `CompactHeight` | `300` / `138` | System·Network 카드 폭 / Network 카드 높이 |
| `ClockWidth` | `380` | Clock 카드 폭(설정 화면도 같은 폭) |
| `MemoFolder` | (비움) | 메모 폴더. 비우면 `@Resources\Memos`. 메모 설정 화면에서 고르면 한글 등은 `%EB%A9%94`처럼 저장됩니다(직접 쓸 때는 영문 경로나 `%USERPROFILE%\Memos`처럼) |
| `MemoBackupFolder` | (비움) | 백업 폴더. 비우면 백업 안 함 |
| `MemoBackupMinutes` / `MemoBackupKeep` | `10` / `20` | 같은 메모의 백업 간격(분) / 메모마다 남길 백업 수 |
| `MemoRows` | `12` | Memo 카드에 보이는 줄 수(4~30). 카드 높이가 따라 바뀝니다 |
| `MemoCheckSeconds` | `3` | 다른 앱에서 고친 내용을 확인하는 간격(초) |
| `MemoEditor` | (비움) | ↗ 버튼으로 열 앱 경로(따옴표 없이). 비우면 기본 연결 앱 |
| `MemoOpaque` | `0` | `1` = Memo 카드만 불투명도 100%(메모 설정 화면의 스위치) |

### 테마 색 바꾸기

색은 `@Resources\Themes\<테마>.inc`에 있습니다. 형식은 `R,G,B,A`이고, A는 불투명도입니다(0 = 투명, 255 = 불투명).
카드 배경만 예외로 `R,G,B`만 적습니다. 불투명도는 모든 테마에 공통으로 `BgAlpha`가 정합니다.

```ini
; 카드 배경색 (R,G,B)
ColorBgRGB=32,22,17
; 포인트 색 (오늘 날짜, 그래프, 버튼)
ColorAccent=214,154,96,255
; 캘린더별 점 색
ColorCal1=214,154,96,255
```

새 테마를 만들려면:
1. `Brown.inc`를 복사해 `Themes\MyTheme.inc`처럼 저장하고 색을 바꿉니다.
2. `Variables.inc`의 `ThemeList`에 이름을 추가합니다.
   - 예: `ThemeList=Brown|Slate|Forest|MyTheme`
   - 설정 화면에는 최대 8개(4개씩 2줄)까지 표시됩니다.
3. Clock 카드의 설정 화면에서 고르거나, `Theme=MyTheme`으로 직접 바꿉니다.

### 컨셉 테마 (폰트 + 카드 배경)

테마 파일은 색 외에 폰트와 카드 그림도 정할 수 있습니다. 정하지 않은 값은 `Variables.inc`의 "Theme defaults"(Segoe UI, 그림 없음)를 씁니다.

| 테마 | 숫자·시계 폰트 | 본문 폰트 | 카드 배경 |
|---|---|---|---|
| Christmas | Emilys Candy | Jua (한글 지원) | 짙은 초록 + 은은한 눈송이, 위쪽에 꼬마전구 줄 |
| Cafe | Gaegu Bold | Gaegu (한글 지원, 손글씨) | 라떼색 종이 결 + 커피잔 자국·원두, 위쪽에 줄무늬 차양 |
| Sunset | Gowun Batang Bold (라틴 글자만) | Gowun Dodum (한글 지원) | 노을빛 적갈색 + 위에서 번지는 햇빛·보케·떨어지는 잎, 위쪽에 전깃줄과 새 |
| Lofi | Outfit TF (고정폭 숫자, 라틴 글자만) | Segoe UI (작은 글자가 선명함) | 밤의 남보라 + 위에서 드는 창빛·비스듬한 분홍 조명·도시 불빛, 위쪽에 레일 조명. 강조색은 네온 핑크, 경고는 앰버 |

```ini
; 폰트: @Resources\Fonts 안의 .ttf/.otf는 자동으로 로드됩니다. 파일 이름이 아닌 글꼴 이름을 씁니다.
FontFace=Jua
FontFaceNum=Emilys Candy
; 글자가 작게 그려지는 폰트면 전체 글자 크기 배율
FontScale=1
; 카드 그림: 카드 전체에 타일로 까는 반투명 텍스처 + 위쪽 가장자리 장식 띠
CardTexture=#@#Images\Christmas\Texture.png
CardTrim=#@#Images\Christmas\Trim.png
CardTrimH=16
```

- 그림은 카드의 둥근 모서리 안쪽으로 잘려 그려지고, **Opacity** 설정을 따라 함께 투명해집니다.
- 그림은 `tools/dev/make-concept-art.py`로 생성했습니다(Pillow 필요). 색이나 무늬를 바꾸려면 스크립트를 고쳐 다시 실행하세요.
- 폰트를 바꾸면 시계의 초·AM/PM 위치가 어긋날 수 있습니다. `tools/dev/font-metrics.py <폰트파일>`이 출력하는 `FontCapTop`, `FontAscent` 등의 값을 테마 파일에 넣으면 맞춰집니다.

---

## 알려진 한계

- **캘린더 반영 지연**: 구글의 iCal 피드 자체가 몇 분에서 몇 시간 늦게 갱신될 수 있습니다. 방금 추가한 일정이 바로 안 보일 수 있습니다.
- **지원하는 반복 규칙**: 매일 / 매주(요일 지정 포함) / 매월(같은 날짜) / 매년, 간격·횟수·종료일, 제외된 날짜와 개별 수정된 회차.
  - **"매월 둘째 화요일"** 같은 규칙은 아직 지원하지 않아 **첫 회차만** 표시됩니다.
- **표시 범위**: 반복 일정은 오늘 기준 1개월 전부터 2개월 뒤까지만 펼칩니다. 그보다 먼 달로 넘기면 반복 일정이 보이지 않습니다.
- **시간대**: 일정은 한국 시간(Asia/Seoul) 기준으로 표시합니다. 다른 시간대를 지정해 만든 일정은 시간이 어긋날 수 있습니다(UTC 일정은 정상 변환됨).
- **음악 탐색**: 진행 바는 클릭으로만 이동하고, 드래그는 안 됩니다(Rainmeter에 마우스 이동 이벤트가 없음).
- **긴 제목**: 길면 `…`으로 잘립니다(스크롤 없음).
- **할 일(Tasks)**: 추가와 완료만 됩니다. 제목·마감일 수정, 삭제, 메모 보기, 완료 취소는 구글 앱에서 하세요. 완료한 할 일은 표시하지 않습니다.
- **Tasks 표시 줄 수**: 카드 높이가 Calendar에 맞춰 고정이라, 한 구역에 들어가지 않는 할 일은 `+N more`로만 표시됩니다(스크롤 없음).
- **GPU 사용률**: 작업 관리자와 같은 방식(엔진 종류별 합 중 가장 큰 값)으로, 숨겨진 PowerShell(`GpuLoad.ps1`)이 2초마다 성능 카운터를 읽어 계산합니다. 이 프로세스는 메모리를 약 80 MB 쓰고, System 위젯을 끄면 1분 안에 스스로 종료됩니다. 위젯을 켠 직후 10~20초는 `0%`로 보일 수 있습니다.
  - Rainmeter에 들어 있는 UsageMonitor 플러그인을 쓰지 않는 이유: 일부 Windows 빌드에서 Rainmeter가 통째로 종료되는 문제가 있었습니다.
- **날씨**: 위치는 Windows 위치 서비스가 주는 만큼만 정확합니다(데스크톱 PC는 IP·Wi-Fi 기반이라 동네 단위로 틀릴 수 있음). 이럴 땐 `WeatherLatitude` / `WeatherLongitude`로 고정하세요.

### 화면 배율이 100%가 아닐 때 (위젯이 흐릿함)

Rainmeter 4.5는 DPI를 인식하지 못하는 앱이라, Windows 배율이 125%·150%이면 Windows가 위젯을 **그림째로 늘려서** 글자와 선이 흐려집니다. 위젯 자체의 안티앨리어싱은 이미 켜져 있으니, 아래처럼 Rainmeter가 실제 해상도로 그리게 하면 선명해집니다.

1. Rainmeter를 종료합니다(트레이 아이콘 우클릭 → **Exit**).
2. `C:\Program Files\Rainmeter\Rainmeter.exe` 우클릭 → **속성** → **호환성** → **높은 DPI 설정 변경**
3. **높은 DPI 조정 동작을 재정의합니다** 체크 → 수행 주체: **애플리케이션** → 확인
4. `Variables.inc`의 `SuiteScale`을 Windows 배율 값으로 바꿉니다(125% → `1.25`, 150% → `1.5`).
5. Rainmeter를 다시 실행합니다. 위젯 위치 좌표도 실제 픽셀 기준이 되므로 겹치면 드래그로 다시 놓습니다.

> Windows 배율을 바꾸면 `SuiteScale`도 함께 바꿔야 합니다.

---

## 문제 해결 — 로그 확인

위젯이 이상하면 Rainmeter 로그를 확인하세요.

1. 트레이의 Rainmeter 아이콘 우클릭 → **정보(About)** → **로그(Log)** 탭
2. 출처가 `MyWindowWidget\...`인 **오류/경고** 줄을 찾습니다.

로그에는 iCal 주소가 기록되지 않습니다. 연결에 실패하면 `[MeasureICal1] (Fetch error) ...`처럼 원인만 남습니다.

---

## 개발 / 패키지 빌드

저장소 구조:

```
MyWindowWidget/            스킨 폴더 (이 README 포함)
  @Resources/     Variables.inc, Styles.inc, CardArt.inc, Themes/, Scripts/, Secrets*.inc
                  Fonts/ (번들 폰트 + 라이선스), Images/ (컨셉 테마 카드 그림)
vendor/           WebNowPlaying DLL(32/64bit) + LICENSE + 출처/해시
tools/            build-rmskin.ps1, dev/ (로그·스크린샷·폰트 메트릭·카드 그림 생성)
```

- **개발 중 실시간 반영**: 스킨 폴더에 저장소를 junction으로 연결하면, 파일을 고치고 새로고침만 하면 됩니다.
  ```bat
  mklink /J "%USERPROFILE%\Documents\Rainmeter\Skins\MyWindowWidget" "<저장소>\MyWindowWidget"
  ```
  - ⚠️ 이렇게 연결된 PC에서는 `.rmskin`을 **설치하지 마세요.** 설치기가 기존 폴더(= junction)를 `@Backup`으로 옮겨 버립니다.
  - Clock 카드의 설정 화면에서 값을 바꾸면 저장소의 `Variables.inc`가 직접 수정됩니다. 커밋하기 전에 diff를 확인하세요.
- **패키지 빌드**: 아래 명령으로 `dist\MyWindowWidget_0.1.0.rmskin`이 만들어집니다.
  ```bat
  powershell -ExecutionPolicy Bypass -File tools\build-rmskin.ps1 -Version 0.1.0
  ```
  - 실제 `Secrets.inc`, 캐시, 받은 캘린더 파일은 패키지에 들어가지 않습니다. 대신 빈 `Secrets.inc`가 들어갑니다.
- **인코딩**: `Scripts\Calendar.lua`, `Tasks.lua`, `Weather.lua`는 일부러 **UTF-16 LE(BOM)**로 저장합니다.
  - 이렇게 해야 Rainmeter가 유니코드 모드로 실행해 일정·할 일 제목과 지역 이름의 이모지·다국어가 깨지지 않습니다.
  - git에는 `.gitattributes`로 UTF-8로 저장됩니다.
  - 다른 `.ini`/`.lua` 파일은 ASCII만 씁니다.

---

## 크레딧

- [WebNowPlaying-Rainmeter](https://github.com/keifufu/WebNowPlaying-Rainmeter) © keifufu — MIT License. 전문은 패키지에 포함된 `@Resources\Licenses\WebNowPlaying.txt`에 있습니다.
- 폰트: [Jua](https://fonts.google.com/specimen/Jua), [Gaegu](https://fonts.google.com/specimen/Gaegu), [Emilys Candy](https://fonts.google.com/specimen/Emilys+Candy), [Gowun Dodum](https://fonts.google.com/specimen/Gowun+Dodum), [Gowun Batang](https://fonts.google.com/specimen/Gowun+Batang), [Outfit](https://fonts.google.com/specimen/Outfit)(숫자를 고정폭으로 바꾼 `Outfit TF`) — SIL Open Font License 1.1. 전문은 `@Resources\Fonts\*-OFL.txt`에 있습니다.
- 날씨: [Open-Meteo](https://open-meteo.com/) — 데이터는 CC BY 4.0(위젯에서는 날씨 툴팁에 출처 표시). 지역 이름: [BigDataCloud](https://www.bigdatacloud.com/) 무료 역지오코딩 API.
- MyWindowWidget: MIT License © 2026 leafbell-sii. 저장소 루트의 `LICENSE`, 패키지에서는 `@Resources\Licenses\MyWindowWidget.txt`에 있습니다.
