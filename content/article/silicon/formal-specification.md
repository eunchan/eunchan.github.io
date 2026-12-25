+++
title = "수학적으로 증명이 가능한 명세서"
date = 2026-12-28
slug = "formal-specification"
[taxonomies]
tags = ["specification", "tla", "fpv", "mathematics"]
[extra]
comments = true
+++

이전에 [어떻게 하면 하드웨어 명세서의 모호함을 없앨 수 있을지에 관한
글][specification]을 간단히 썼었습니다.

그때 스펙(명세서)을 자주 쓰던 때라, 명세서의 모호함으로 인해 하드웨어 설계가
바뀌거나 의도에 맞지 않게 설계되는 일을 꽤 많이 겪었습니다. 그때에는 어떻게
명세서를 모호함 없이 쓸 수 있을까 고민을 했었고, [Attempto Controlled English][]
같은 것도 검색해 보고 했던 기억이 납니다.

최근 AI가 수학 난제를 풀었다는 뉴스가 잇따라 나오면서, 거기에 자주 등장하는
[Lean 언어][Lean]를 접하게 됐습니다. 그러자 문득 다시 궁금증이 일었습니다.

> '수학 논문을 컴퓨터가 검증 가능한 언어로 풀어낼 수 있다면, 스펙 문서 또한
> 가능하지 않을까?'

최근 팀을 옮기고 다시 디자인 업무에 적극적으로 참여하면서 이 고민은 더
절실해졌습니다. 이제 제가 디자인을 잘한다고 말하기도 어렵고, 설령 잘한다 해도
AI가 훨씬 빠르게 해내니 그게 자랑이 되지도 않는 세상이 되었기 때문입니다.
그렇다면 제가 직접 잘하지 못하더라도 AI를 써서 깔끔하게 디자인할 수 있어야
살아남겠다는 생각이 들었습니다.

그러기 위해 무엇이 필요할까 고민해 보니, 결국 AI가 만들어 내는 결과물(RTL
코드)이 처음 목적(스펙)에 최대한 가깝게 나오도록 하는 게 시행착오를 줄이는
길이더군요. 자연스럽게 **"스펙 문서의 모호함을 없애고, 실제 디자인(또는
마이크로아키텍처 문서)과의 정합성을 어떻게 검증할 것인가?"**라는 화두로
이어졌습니다.

그동안 저는 제가 가정한 내용을 Assertion Property로 적어 두는 방식을 써
왔습니다. 하지만 이 방식은 디자인이 거의 끝났거나 최소한 인터페이스가 정해진
뒤에 몇 가지 프로토콜 가정을 덧붙이는 수준이라, 전체 스펙을 대변한다고 보기는
어려웠습니다.

스펙을 Lean처럼 수학적으로 증명할 방법이 없을지 찾아보니, 예전부터 이런 고민을
해 온 흔적이 꽤 많더군요. 지난 글을 쓴 시점과 지금 사이에도 변화가 꽤 있었고요.

Lean 같은 정리 증명기도 있지만, 하드웨어 아키텍처 스펙에서는 주로 상태 공간을
자동으로 탐색하는 모델 체킹이나 실행 가능한 명세 언어를 씁니다. 게다가 하나의
언어로 칩 전체를 다 표현하려 하기보다, 제어 프로토콜·프로세서 ISA·연산
데이터패스·RTL 블록처럼 레이어를 나눠 각기 다른 도구를 쓰더군요.

먼저 제어와 프로토콜 쪽에서는 오래전부터 [TLA+][]를 써 왔습니다. TLA+는 분산
시스템뿐 아니라 캐시 일관성 같은 하드웨어 프로토콜의 상태와 규칙을 정의하고
검증하는 데에도 쓰입니다. 다만 클럭이나 비트 폭 같은 하드웨어 구현 디테일을
다루지 않고, 문법도 의도적으로 프로그래밍 언어와 다르게 설계해서 처음 접할 때
진입 장벽이 꽤 높아 보였습니다.

프로세서 ISA 영역에서는 변화가 더 뚜렷합니다. ARM의 [Architecture Specification
Language (ASL)][ASL]과 RISC-V의 [Sail][] 덕분에 ISA 자체를 형식 언어로 정의하고
검증할 수 있게 되었습니다. 이제는 ARM이 아예 ASL로 ISA 스펙을 배포한다고
하더군요.

연산이나 암호 같은 데이터패스 영역에서는 보통 C나 Python으로 Golden Model을
만들어 하드웨어와 비교합니다. 시뮬레이션으로는 어디까지나 만들어 둔 테스트
벡터만 통과하는지 확인할 수 있을 뿐이지만, 실무에서는 C/C++ 모델이나 Cryptol을
SEC/DPV 도구(JasperGold C2RTL, Hector 등)와 연결해 RTL과의 수학적 동치성을
증명하는 기준 모델로도 쓰더군요.

실제 RTL 블록을 검증할 때는 Formal Property Verification (FPV)이 이미 오랫동안
쓰이고 있습니다. 하지만 앞서 말씀드렸듯, 흩어진 Property 모음만으로 아키텍처
스펙 전체를 표현하기는 쉽지 않더라고요.

정리해 보면, 아키텍처 단계에서 수학적으로 증명하기 좋은 영역은 Protocol,
Arbitration, Memory Coherency, Global State Machine, Security 정도입니다. 반면
Throughput, Latency, PPA 같은 성능·물리 지표는 TLA+나 Formal Property만으로
다루기 어려워 보입니다.

## Formal Specification to Formal Property

그렇다면 Throughput·Latency나 PPA는 기존처럼 PRD에 적고 시뮬레이션과 PPA 도구로
검증하되, 나머지 프로토콜과 상태 규칙만 TLA+ 같은 도구로 적어 디자인과의
정합성을 확인할 수 있을까요?

아쉽지만 아직 아키텍처 스펙에서 RTL 검증용 Property까지 자동으로 이어지지는 않는
듯합니다. 최근에는 난해한 TLA+ 문법을 보완한 [Quint][]라는 언어가 나와 눈길을
끕니다. 함수형 언어나 SystemVerilog에 익숙한 사람이라면 훨씬 읽기 쉬운
문법이더군요. 다만 Quint 역시 원래 분산 소프트웨어를 위해 만들어진 도구라
클럭이나 비트 폭 개념이 없고, 여기서 정의한 스펙을 곧바로 SVA 같은 Formal
Property로 변환해 주는 상용 도구도 아직 없습니다. 결국 RTL 신호와 타이밍에 맞춰
옮기는 과정에는 사람이나 AI의 손길이 필요합니다.

물론 레지스터 맵이나 인터페이스, 내부 FSM 정의가 별도의 Single Source of Truth로
관리된다면, 이를 바탕으로 Quint 스펙에서 Property를 뽑아내는 흐름도 생각해 볼 수
있습니다. 다만 변환 과정에서 사람이든 AI든 실수가 끼어들 여지가 있어, 실제 적용
방식은 좀 더 살펴봐야겠습니다.

## Quint로 직접 검증해 보기: OpenTitan KMAC 예제

말로만 살펴보기에는 감이 덜 와서, 예전에 [OpenTitan 글][opentitan]에서 소개했던
오픈소스 보안 칩의 KMAC/SHA3 스펙 일부를 직접 Quint로 옮겨 보았습니다.

OpenTitan KMAC에는 여러 제어, 보안 규칙이 얽혀 있습니다. 그중 아키텍처 단계에서
실수하기 쉬운 핵심 규칙 네 가지만 추려보겠습니다.

- **Priority:** KeyMgr 같은 하드웨어 인터페이스(`AppIntf`)에서 오는 요청은
  소프트웨어 요청보다 우선권을 가집니다.
- **Entropy Readiness:** SW가 연산을 시작할 때 엔트로피가 준비되지 않았으면
  `Error` 상태로 넘어갑니다.
- **Secret Key:** `AppIntf`의 비밀 데이터가 내부 Keccak 상태에 남아 있는
  동안에는 SW가 소유권을 잡거나 `STATE` 윈도우 값을 읽을 수 없습니다.
- **Zeroization:** 연산이 끝나거나 에러에서 복구해 `Idle`로 돌아올 때는 내부
  상태가 깨끗이 지워져 있어야 합니다.

클럭이나 데이터패스 연산은 모두 떼어내고 상태 전이와 보안 불변식만 옮기면 아래
모델이 됩니다. 일부러 실수 하나를 넣어 두었습니다. `app_finish`에서 *AppIntf
연산이 끝나면 Idle로 돌아간다*고만 적고, 내부 상태를 지우는 조건(`state_clean' =
true, state_secret' = false`)을 빠뜨린 상태입니다.

```quint
module kmac_arch {
  var fsm: str           // "Idle" | "Absorb" | "Squeeze" | "Error"
  var owner: str         // "None" | "SW" | "App"
  var entropy_ready: bool
  var app_req: bool
  var state_clean: bool
  var state_secret: bool

  action init = all {
    fsm' = "Idle", owner' = "None",
    entropy_ready' = false, app_req' = false,
    state_clean' = true, state_secret' = false,
  }

  action entropy_becomes_ready = all {
    not(entropy_ready), entropy_ready' = true,
    fsm' = fsm, owner' = owner, app_req' = app_req,
    state_clean' = state_clean, state_secret' = state_secret,
  }

  action app_request_arrives = all {
    not(app_req), app_req' = true,
    fsm' = fsm, owner' = owner, entropy_ready' = entropy_ready,
    state_clean' = state_clean, state_secret' = state_secret,
  }

  // AppIntf 우선 시작: Idle이고 엔트로피가 준비되었을 때 점유
  action app_start = all {
    fsm == "Idle", app_req, entropy_ready,
    fsm' = "Absorb", owner' = "App", app_req' = false,
    state_clean' = false, state_secret' = true,
    entropy_ready' = entropy_ready,
  }

  // [스펙 누락] Idle 복귀만 적고 내부 상태 소거를 빠뜨린 경우
  action app_finish = all {
    fsm == "Absorb", owner == "App",
    fsm' = "Idle", owner' = "None",
    state_clean' = state_clean, state_secret' = state_secret,
    entropy_ready' = entropy_ready, app_req' = app_req,
  }

  // SW 시작: App 요청이 없을 때만 진입 (엔트로피 없으면 Error)
  action sw_start = all {
    fsm == "Idle", not(app_req),
    if (not(entropy_ready)) all {
      fsm' = "Error", owner' = owner,
      state_clean' = state_clean, state_secret' = state_secret,
    } else all {
      fsm' = "Absorb", owner' = "SW",
      state_clean' = false, state_secret' = state_secret,
    },
    entropy_ready' = entropy_ready, app_req' = app_req,
  }

  action sw_process = all {
    fsm == "Absorb", owner == "SW",
    fsm' = "Squeeze", owner' = owner,
    entropy_ready' = entropy_ready, app_req' = app_req,
    state_clean' = state_clean, state_secret' = state_secret,
  }

  action sw_done = all {
    fsm == "Squeeze", owner == "SW",
    fsm' = "Idle", owner' = "None",
    state_clean' = true, state_secret' = false,
    entropy_ready' = entropy_ready, app_req' = app_req,
  }

  action sw_err_processed = all {
    fsm == "Error",
    fsm' = "Idle", owner' = "None",
    state_clean' = true, state_secret' = false,
    entropy_ready' = entropy_ready, app_req' = app_req,
  }

  action step = any {
    entropy_becomes_ready, app_request_arrives,
    app_start, app_finish,
    sw_start, sw_process, sw_done, sw_err_processed,
  }

  // SW가 STATE 윈도우를 읽을 때 관측하는 값
  val sw_read_state =
    if (owner == "SW" and fsm == "Squeeze") "Digest" else "Zero"

  // 불변식 1: App 비밀 상태가 남아 있으면 SW는 소유권도, STATE 값도 얻지 못함
  val no_app_secret_leak =
    state_secret implies (owner != "SW" and sw_read_state == "Zero")

  // 불변식 2: Idle 상태에서는 소유자가 없고 내부 상태가 깨끗함
  val clean_on_idle =
    (fsm == "Idle") implies (owner == "None" and state_clean and not(state_secret))

  val all_invariants = no_app_secret_leak and clean_on_idle
}
```

이 파일에 `quint verify`를 돌려 보안 불변식(`no_app_secret_leak`)을 검사해
보았습니다. 별도 테스트 벡터를 하나도 짜지 않았는데, 몇 초 만에 불변식이 깨지는
실행 경로가 반례로 출력됩니다.

```text
$ quint verify --invariant=no_app_secret_leak kmac_arch.qnt
...
An example execution:

[State 0] { fsm: "Idle",   owner: "None", app_req: false, \
  entropy_ready: false, state_clean: true,  state_secret: false }
[State 1] { fsm: "Idle",   owner: "None", app_req: true,  \
  entropy_ready: false, state_clean: true,  state_secret: false }
[State 2] { fsm: "Idle",   owner: "None", app_req: true,  \
  entropy_ready: true,  state_clean: true,  state_secret: false }
[State 3] { fsm: "Absorb", owner: "App",  app_req: false, \
  entropy_ready: true,  state_clean: false, state_secret: true  }
[State 4] { fsm: "Idle",   owner: "None", app_req: false, \
  entropy_ready: true,  state_clean: false, state_secret: true  }
[State 5] { fsm: "Absorb", owner: "SW",   app_req: false, \
  entropy_ready: true,  state_clean: false, state_secret: true  }

[violation] Found an issue (3464ms).
  ❌ no_app_secret_leak
error: found a counterexample
```

counter example을 따라가 보면 시나리오가 한눈에 들어옵니다. `AppIntf`가 연산을
마치고 `Idle`로 돌아갔지만(`State 3 -> 4`), 내부 비밀 상태(`state_secret`)가
지워지지 않은 채 남았습니다. 그 직후 SW가 정상적으로 연산을 시작하자(`State 5`),
SW가 이전 연산의 비밀 데이터가 남아 있는 Keccak 버퍼를 그대로 넘겨받게 된
것입니다.

이제 `app_finish`에 초기화 조건을 넣고 다시 검증해 보겠습니다.

```quint
  action app_finish = all {
    fsm == "Absorb", owner == "App",
    fsm' = "Idle", owner' = "None",
    state_clean' = true, state_secret' = false,
    entropy_ready' = entropy_ready, app_req' = app_req,
  }
```

```text
$ quint verify --invariant=all_invariants kmac_arch.qnt
...
The outcome is: NoError
[ok] No violation found (3239ms).
```

두 불변식(`no_app_secret_leak`, `clean_on_idle`) 모두 위반 없이 통과합니다. 이
모델은 클럭과 파이프라인을 떼어낸 추상 모델이고, `quint verify`의 기본 탐색
깊이(10) 안에서 확인한 결과입니다. 그래도 RTL을 한 줄도 쓰기 전에 스펙에서
놓치기 쉬운 예외 흐름을 이렇게 명확하게 검증해 볼 수 있다는 점이
인상적이었습니다.

## 마무리하며

AI 도움을 받아 Quint 스펙을 작성하고 실행해보니 하드웨어 설계에서 Formal
Specification이 가지는 장점이 꽤 명확히 보입니다. 하지만, 여전히 스펙과
디자인과의 정합성은 사람이나 AI를 이용해서 스펙 -> SVA로 옮겨야 하는 부분이
있어서, 매끄럽지는 않은 듯합니다. 아직 하나의 언어가 모든 부분을 다 포함할 수는
없고, Markdown 문서, SystemRDL 레지스터 정의, C나 Python Golden Model, 그리고
상태 전이, 프로토콜 계약 (TLA+, Quint)으로 역할을 나눠야 하는 상황입니다.

그럼에도 순수하게 문서로만 정의된 스펙보다는 수학적 검증이 가능하다는 점에서
조금은 복잡한 과정을 거칠만 한 의미가 있다고 봅니다.

[specification]: ./specification.md
[opentitan]: ./opentitan.md
[Attempto Controlled English]: http://attempto.ifi.uzh.ch/site/
[Lean]: https://lean-lang.org/
[TLA+]: https://lamport.azurewebsites.net/tla/tla.html
[ASL]: https://support.arm.com/architectures/architecture-specification-language
[Sail]: https://github.com/riscv/sail-riscv
[Quint]: https://quint.sh/
