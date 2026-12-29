# 빌딩 낙하 주의

하늘에서 떨어지는 빌딩을 스틱맨이 베어 부수는 웹 게임. 설치할 패키지가 없는 순수 HTML과 JavaScript입니다.

- 무기 7종, +20 강화, 9단계 변신
- 패러디 건물 100곳을 중간, 엘리트, 보스 등급으로 수집
- 보스 상자와 가방, 파괴 방지권, 하락 방지권, 강화 +1권
- 온라인 랭킹 (Supabase)
- 오늘의 도전, 라이벌 대결, 결과 카드 공유, 기록 백업 코드
- 광고 ID를 넣으면 켜지는 애드센스 연결부

## 구성

| 경로 | 내용 |
|---|---|
| `index.html` | 소개 페이지 (검색, 광고 심사, 블로그 링크용) |
| `play/index.html` | 게임 전체. 파일 하나로 동작 |
| `ads.js` | 광고 연결부. ID가 없으면 꺼짐 |
| `privacy.html` | 개인정보 안내 |
| `ranking/supabase.sql` | 온라인 랭킹 표와 함수 |
| `build.sh` | 주소와 광고 ID를 채워 `dist/`를 만드는 스크립트 |
| `.github/workflows/pages.yml` | GitHub Pages 자동 배포 |

## 내 컴퓨터에서 실행

```bash
./build.sh
python3 -m http.server 8000 -d dist
```

`http://localhost:8000`을 엽니다.

## GitHub에 올리기

```bash
git init -b main
git add .
git commit -m "빌딩 낙하 주의 첫 공개"
gh repo create building-smash --public --source=. --push
```

GitHub Pages로 띄우려면 저장소의 Settings > Pages에서 Source를 **GitHub Actions**로 바꾸고, Actions 탭에서 배포를 다시 실행합니다.

## 설정값

GitHub는 Settings > Secrets and variables > Actions > **Variables**에, 다른 호스팅은 환경 변수에 넣습니다. 모두 비워도 게임은 동작합니다.

| 이름 | 예시 | 쓰임 |
|---|---|---|
| `SITE_URL` | `https://example.com` | 링크 미리보기, 사이트맵 |
| `ADSENSE_CLIENT` | `ca-pub-1234567890123456` | 넣으면 광고가 켜지고 `ads.txt`가 생김 |
| `ADSENSE_SLOT` | `1234567890` | 소개 페이지의 본문 광고 |
| `CONTACT_EMAIL` | `me@example.com` | 개인정보 안내의 문의처 |
| `SUPABASE_URL` | `https://abcd.supabase.co` | 온라인 랭킹 서버 |
| `SUPABASE_KEY` | `sb_publishable_...` | 공개 키. 비밀 키를 넣으면 빌드가 멈춤 |

## 온라인 랭킹 켜기

1. supabase.com에서 무료 프로젝트를 만듭니다. 지역은 서울이 가장 빠릅니다.
2. SQL Editor에 `ranking/supabase.sql` 전체를 붙여넣고 실행합니다.
3. 프로젝트의 Connect 창에서 Project URL과 Publishable key를 찾아 위 설정값 `SUPABASE_URL`, `SUPABASE_KEY`에 넣습니다.
4. Actions 탭에서 배포를 다시 실행합니다.

알아둘 점:

- 공개 키는 브라우저에 드러나도 되는 키입니다. 표는 막혀 있고 등록, 조회, 내 기록 삭제 함수만 부를 수 있습니다.
- 게임에서 나올 수 없는 점수는 서버가 거절합니다. 그래도 점수를 브라우저에서 계산하므로 그럴듯하게 꾸민 점수까지 완전히 막지는 못합니다. 이상한 기록은 Table Editor의 `bs_scores`에서 지우세요.
- 무료 프로젝트는 7일 동안 접속이 거의 없으면 멈춥니다. 대시보드에서 다시 켤 수 있습니다.

## 광고를 붙일 때

1. **호스팅을 옮깁니다.** GitHub Pages는 상업적 거래가 주목적인 사이트에 쓸 수 없습니다. 광고 수익을 낼 계획이면 Cloudflare Pages 같은 곳에 이 저장소를 연결하고 빌드 명령을 `bash build.sh`, 출력 폴더를 `dist`로 지정하세요. 옮길 곳의 약관도 확인하세요.
2. **자체 도메인을 연결합니다.** `ads.txt`가 도메인 최상위에 있어야 합니다.
3. **애드센스에 사이트를 등록**하고 승인을 받은 뒤 `ADSENSE_CLIENT`를 넣습니다.
4. **게임 광고(H5 Games Ads)는 따로 신청**합니다. 승인 전에는 게임 속 광고가 나오지 않을 수 있습니다.
5. `play/?adtest`로 열어 시험 광고를 확인합니다. 내 사이트의 진짜 광고를 직접 누르면 안 됩니다.
6. 유럽 방문자가 있다면 애드센스의 개인정보 및 메시지 메뉴에서 동의 창을 켭니다.

게임 광고는 두 곳에만 나옵니다.

- 세 판에 한 번, '다시 하기'를 눌렀을 때 전면 광고
- 게임이 끝난 뒤 이용자가 직접 고르는 '광고 보고 코인 받기'

플레이 중에는 광고가 나오지 않습니다.

## 이름과 권리

건물과 회사 이름은 비틀었고 로고는 쓰지 않았습니다. 실제 건물, 회사와 관련 없는 패러디입니다. 이름을 비틀었다고 상표나 부정경쟁 문제가 완전히 사라지지는 않습니다. 수익화하기 전에 전문가에게 확인하는 것을 권합니다.

건물 이름은 `play/index.html`에서 `const D=[` 아래의 `n:` 값을 고치면 바뀝니다. 저장 기록이 순서를 쓰므로 순서는 바꾸지 말고, 새 건물은 맨 뒤에 추가하세요.

라이선스 파일은 넣지 않았습니다. 별도로 정하기 전까지 코드의 권리는 저작자에게 있습니다.

글꼴은 Google Fonts의 Black Han Sans와 IBM Plex Sans KR(SIL Open Font License)입니다.
