---------------------------- MODULE Pledge ----------------------------
\* Enoogh 一期承诺的扣钱规则，对照 pbz13p/enoogh index.html：
\*   dayStatus / graceOpen（补卡到第二天中午）、settle（漏练记待扣、周日扣、结营全扣）、
\*   appealSheet（申诉待扣的一天 / 今天报备）、#undoDone（今天撤回打卡）。
\* 一天 = 上午（补卡还开着）+ 下午。练习日按每天都练来建模。
EXTENDS Naturals, FiniteSets

CONSTANTS N,      \* 一期几天（真实是 28，这里取小）
          Stake,  \* 承诺金（单位：一次漏练扣的钱）
          Per,    \* 漏一天扣多少
          Grace,  \* 这个目标能不能第二天中午前补卡（早睡、戒奶茶）
          Hard    \* 硬核模式：不能申诉

Days == 1..N
VARIABLES day, noon, st, led, amt, used, finished
vars == <<day, noon, st, led, amt, used, finished>>

\* 代码里的 graceOpen：昨天、今天中午前、这个目标允许补卡
GraceOpen(d) == Grace /\ d = day - 1 /\ ~noon
Owed == {d \in Days : led[d] \in {"pending", "charged"}}
RECURSIVE SumOf(_)
SumOf(S) == IF S = {} THEN 0 ELSE LET d == CHOOSE x \in S : TRUE IN amt[d] + SumOf(S \ {d})

\* settle()：过去的、还没打卡、补卡也关了的日子 → 记一笔待扣（扣满承诺金就记 0，作废）
Settle(dy, nn) ==
  [d \in Days |->
     IF led[d] = "none" /\ d < dy /\ d <= N /\ st[d] = "todo"
        /\ ~(Grace /\ d = dy - 1 /\ ~nn)
     THEN "new" ELSE led[d]]

Init == /\ day = 1 /\ noon = FALSE
        /\ st = [d \in Days |-> "todo"]
        /\ led = [d \in Days |-> "none"]
        /\ amt = [d \in Days |-> 0]
        /\ used = 0 /\ finished = FALSE

\* 新记的待扣一次只会有一笔（每次时间只走一步），按代码算金额
Book(newLed) ==
  LET fresh == {d \in Days : newLed[d] = "new"}
      already == SumOf(Owed)
  IN IF fresh = {} THEN /\ led' = led /\ amt' = amt
     ELSE LET d == CHOOSE x \in fresh : TRUE
              a == IF Per < Stake - already THEN Per ELSE IF Stake > already THEN Stake - already ELSE 0
          IN /\ led' = [led EXCEPT ![d] = IF a > 0 THEN "pending" ELSE "void"]
             /\ amt' = [amt EXCEPT ![d] = a]

YouCheckIn == /\ ~finished /\ day <= N /\ st[day] = "todo"
              /\ st' = [st EXCEPT ![day] = "done"]
              /\ UNCHANGED <<day, noon, led, amt, used, finished>>

YouCheckInLate == /\ ~finished /\ day >= 2 /\ GraceOpen(day - 1) /\ st[day - 1] = "todo"
                  /\ st' = [st EXCEPT ![day - 1] = "done"]
                  /\ UNCHANGED <<day, noon, led, amt, used, finished>>

YouUndo == /\ ~finished /\ day <= N /\ st[day] = "done"
           /\ st' = [st EXCEPT ![day] = "todo"]
           /\ UNCHANGED <<day, noon, led, amt, used, finished>>

\* 今天报备：页面只看“不是硬核模式”，没看还剩几次（代码原样）
YouExcuseToday == /\ ~finished /\ ~Hard /\ day <= N /\ st[day] = "todo"
                  /\ st' = [st EXCEPT ![day] = "excused"] /\ used' = used + 1
                  /\ UNCHANGED <<day, noon, led, amt, finished>>

\* 申诉待扣的一天：按钮只在还剩次数时出现
YouAppeal == \E d \in Days :
               /\ ~finished /\ ~Hard /\ used < 2 /\ led[d] = "pending"
               /\ st' = [st EXCEPT ![d] = "excused"] /\ used' = used + 1
               /\ led' = [led EXCEPT ![d] = "void"]
               /\ UNCHANGED <<day, noon, amt, finished>>

NoonPasses == /\ ~finished /\ ~noon /\ noon' = TRUE
              /\ Book(Settle(day, TRUE))
              /\ UNCHANGED <<day, st, used, finished>>

\* 过了午夜；最后一天过完、补卡也关了，就结营：剩下的待扣全部扣掉
MidnightPasses == /\ ~finished /\ noon /\ day <= N
                  /\ day' = day + 1 /\ noon' = FALSE
                  /\ Book(Settle(day + 1, FALSE))
                  /\ UNCHANGED <<st, used, finished>>

FinalSettle == /\ ~finished /\ day = N + 1 /\ ~GraceOpen(N)
               /\ finished' = TRUE
               /\ led' = [d \in Days |-> IF led[d] = "pending" THEN "charged" ELSE led[d]]
               /\ UNCHANGED <<day, noon, st, amt, used>>

\* 周日合并扣：通知满 24 小时的待扣（这里简化为任意时候都可能轮到）
SundayCharge == \E d \in Days : /\ ~finished /\ led[d] = "pending" /\ d <= day - 2
                  /\ led' = [led EXCEPT ![d] = "charged"]
                  /\ UNCHANGED <<day, noon, st, amt, used, finished>>

Done == finished /\ UNCHANGED vars

Next == YouCheckIn \/ YouCheckInLate \/ YouUndo \/ YouExcuseToday \/ YouAppeal
        \/ NoonPasses \/ MidnightPasses \/ FinalSettle \/ SundayCharge \/ Done

\* ---- 规则（读的人同意的） ----
NeverOverStake == SumOf(Owed) <= Stake
DoneDayNeverPays == \A d \in Days : st[d] = "done" => led[d] \in {"none", "void"}
ExcusedDayNeverCharged == \A d \in Days : st[d] = "excused" => led[d] # "charged"
AppealLimit == used <= (IF Hard THEN 0 ELSE 2)
GraceIsNotMiss == \A d \in Days : GraceOpen(d) => led[d] = "none"
FinishedHasNoPending == finished => \A d \in Days : led[d] # "pending"
=============================================================================
