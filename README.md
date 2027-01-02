# A Markov Chain Approximation of Encounter Mechanics in Turn-based RPG game.

**Author:** Sakdichok N.
**Date:** 30 December 2026

## 1. Introduction

The curiosity began when I first played Octopath Traveler 2, wondering why I encountered monsters so often. So I looked up online and found that the chance of encountering a monster at night is greater than during the day. And sprinting may also increase the chance, possibly through a hidden meter in the game. 
So I decided to create a sensitivity analysis of the encounter rate under day/night scaling, by using $\{\text{Green, Yellow, Red}\}$ as danger level, and $\text{a day/night multiplier } \alpha$.

$\quad$ Define: $p_i$ as chance of encountering monsters in daytime 

$$ P(\text{encounter} \mid \text{in color } i)$$

Where $p_i$ takes one value per state

- $p_G \leftarrow \text{Smallest chance to encounter monsters}$
- $p_Y \leftarrow \text{Medium chance to encounter monsters}$
- $p_R \leftarrow \text{Greatest chance to encounter monsters}$

So I assume the game rule is $`p_G < p_Y < p_R`$, where each $p_i$ satisfies $0 < p_i \le 1$.

### Day/Night Dynamic

1. **During the day:** $\text{Let}$ $\alpha = 1$.  

2. **During the night:** $\text{Let}$ $\alpha \in [1,\min(2.5, \frac{1}{p_R})]$.

*(note* the reason I capped it at 2.5 is that if a player chooses a very small $p_R$, this would allow the night multiplier $\alpha$ to reach 10.)

Now introduce: $m_i$.

- **Day:** ($\alpha = 1$): $m_i = p_i$
- **Night:** $m_i = \alpha\, p_i$

Since $p_G < p_Y < p_R$, the largest value is $m_R = \alpha\, p_R$. The condition $\alpha \le \tfrac{1}{p_R}$ gives $m_R \le 1$, so every $m_i \le 1$

## 2. Setup Markov Chain

Here:

```mermaid
flowchart LR
    Green -->|"1 - <i>m</i><sub>G</sub>"| Yellow -->|"1 - <i>m</i><sub>Y</sub>"| Red -->|"<i>m</i><sub>R</sub>"| Green
    Green -->|"<i>m</i><sub>G</sub>"| Green
    Yellow -->|"<i>m</i><sub>Y</sub>"| Green
    Red --> |"1 - <i>m</i><sub>R</sub>"|Red
```

**Example:**

- **During the day** ($\alpha = 1$): $p_G = 0.01$, so $m_G = 0.01$. The probability of a battle on green is $0.01$, while no battle on green $(1-m_G)$ is $1 - 0.01 = 0.99$.
- **During the night:** $p_R = 0.1$, so $\tfrac{1}{p_R} = 10$ and $\alpha \in [1, \min(2.5, 10)] = [1, 2.5]$. At the maximum, $\alpha = 2.5$, we get $m_R = \alpha \cdot p_R = 2.5 \times 0.1 = 0.25$. The probability of a battle on red is $0.25$, while no battle on red $(1-m_R)$ is $1 - 0.25 = 0.75$.

The table will look like

| Current↓ / Next→ | **Green** | **Yellow** | **Red** |
| ---------------- | --------- | ---------- | ------- |
| **Green**        | $m_G$     | $1 - m_G$  | $0$     |
| **Yellow**       | $m_Y$     | $0$        | $1-m_Y$ |
| **Red**          | $m_R$     | $0$        | $1-m_R$ |

Let $A$ to be the transition matrix

$$
A = 
\begin{bmatrix}
m_G & 1-m_G & 0 \\
m_Y & 0 & 1-m_Y \\
m_R & 0 & 1-m_R
\end{bmatrix}
$$

<a id="section2-example"></a>

### Example

Now, we can test with example values.

Let $x_{g,i}$ be the probability of player's being in each state color after $g$ steps where $i \in \{G, Y, R\}$.

Assume that during daytime, the character begins moving immediately after the game finishes loading. At this initial instant $x_0$, the system is deterministically in the Green state (where your encounter chance is lowest).

$$\text{Initial state} x_0 = \begin{bmatrix} 1 & 0 & 0 \end{bmatrix} $$

$\text{Let}$  $m_i$ ${=}$ $( 0.01, 0.04, 0.1)$
so

$$
A = \begin{bmatrix}
0.01 & 0.99 & 0 \\
0.04 & 0 & 0.96 \\
0.1 & 0 & 0.90
\end{bmatrix}
$$

according to **Markov chain state transition equation**

$$x_g = x_{g-1} \cdot A \quad \text{and} \quad x_g = x_0 \cdot A^g$$ 

$\text{After 1 step: }$<span id="x1">$x_1$</span>

$$x_1 = x_0 \cdot A$$

$$
x_1 = \begin{bmatrix} 1 & 0 & 0 \end{bmatrix} \cdot
\begin{bmatrix}
0.01 & 0.99 & 0\\
0.04 & 0 & 0.96\\
0.1 & 0 & 0.90 
\end{bmatrix} =\begin{bmatrix} 0.01 & 0.99 & 0 \end{bmatrix}
$$

$\text{After 2 steps:}$ $x_2$

$$
x_2 = \begin{bmatrix} 0.01 & 0.99 & 0 \end{bmatrix} \cdot
\begin{bmatrix}
0.01 & 0.99 & 0 \\
0.04 & 0 & 0.96 \\
0.1 & 0 & 0.90 
\end{bmatrix} =\begin{bmatrix} 0.0397 & 0.0099 & 0.9504 \end{bmatrix}
$$

$\text{After 2 steps}$, the chances of you being in $\{G, Y, R\}$ are

$$\begin{bmatrix} 0.0397 & 0.0099 & 0.9504 \end{bmatrix}$$

which add up to 1

--- 

#### Find encounter chance 

To find the overall probability of encounter regardless of color you are on; you can use **Conditional probability**
*(note* **E** *stands for **Encounter**)*

$$P(U \mid V) = \frac{P(U \cap V)}{P(V)} \implies P(U \cap V) = P(U \mid V) \times P(V)$$

**The overall probability is the sum of each color's encounter chance**

$$P(E) = P(\text{Red} \cap E) + P(\text{Yellow} \cap E) + P(\text{Green} \cap E)$$

Each term is the chance of being in that color and having an encounter. 
For example,

$\text{Red is } P(\text{Red} \cap E) \text{ using }$ 

$$x_2 = \begin{bmatrix} 0.0397 & 0.0099 & 0.9504 \end{bmatrix}$$

$$P(Red \cap E) = P(E \mid Red) \times P(Red)$$

$$P(Red \cap E)= m_R \times x_R$$

where $P(E \mid \text{Red}) = m_R = 0.1$ and $P(\text{Red}) = x_R = 0.9504$. So the chance of being in red **and** having an encounter is

$$P(\text{Red} \cap E) = 0.1 \times 0.9504 = 0.09504$$

Here is the table:

| Stay in | Chance of being there $x_i$ | Encounter chance $m_i$ | Product  |
| ------- | --------------------------- | ---------------------- | -------- |
| Green   | 0.0397                      | 0.01                   | 0.000397 |
| Yellow  | 0.0099                      | 0.04                   | 0.000396 |
| Red     | 0.9504                      | 0.1                    | 0.09504  |
| Total   |                             |                        | 0.095833 |

$$P(E) = \sum_i m_i\, x_i = 0.095833$$

The chance of <span id="walk-encounter">encounter</span> on the next step *(step 3, after 2 steps)* is approximately 9.58%

--- 

#### Find the chance of at least one encounter during the first g steps

As the player continues walking, the probability of encountering at least one monster keeps increasing with the number of steps taken. However, this is different from the encounter probability on a single step, which only measures the chance of encountering a monster during the next step.

$\quad$ So in this section we want to find at least one encounter as we keep moving.
To solve this, we can write $A$ matrix in terms of $B + C$ 

- $B$ is encounter matrix
- $C$ is no encounter matrix

$$
\begin{bmatrix}
m_G & 0 & 0 \\
m_Y & 0 & 0\\
m_R & 0 & 0
\end{bmatrix}_{B}+
\begin{bmatrix}
0& 1-m_G  & 0 \\
0& 0 & 1-m_Y\\
0& 0 & 1-m_R
\end{bmatrix}_{C}=
\begin{bmatrix}
m_G& 1-m_G  & 0 \\
m_Y& 0 & 1-m_Y\\
m_R& 0 & 1-m_R
\end{bmatrix}_{A}
$$

Let $E_g$ be the event **"at least one encounter during the first $g$ steps"**. *(This differs from $E$ above, which was an encounter on one single step.)*

now we can write $x_g = y_g +z_g$ meaning
$$P(i) = P(i \cap E_g) + P(i \cap  \text{not} E_g)$$

$$x_{g,i} = y_{g,i} + z_{g,i}$$

- $z_{g,i} = P(i \cap \text{not } E_g)$:the probability of being in color $i$ with **no** encounter in the $g$ steps. Only $C$ allows this, so $z_g = x_0 C^g$.
- $y_{g,i} = P(i \cap E_g)$: the probability of being in color $i$ with **at least one** battle by step $g$, we can not do $y_g = x_0B^g$ directly. Because $B$ only tracks paths with a battle on every step, not at least one.

so to find the chances of encounter at least 1 battle is

$$P(E_g) =1 - \sum_i z_{g,i}$$

where $$z_g = x_0C^g$$ in this case $g$ is 2

$z_2 = x_0C^2$

$$
z_2=
\begin{bmatrix}
1 & 0 & 0 \\
\end{bmatrix}\times
\begin{bmatrix}
0 & 0.99 & 0 \\
0 & 0 & 0.96 \\
0 & 0 & 0.90
\end{bmatrix} \times
\begin{bmatrix}
0 & 0.99 & 0 \\
0 & 0 & 0.96 \\
0 & 0 & 0.90
\end{bmatrix}
$$

$$
z_{2,i} = P(i \cap \text{not} E_2) = 
\begin{bmatrix}
0 & 0 & 0.9504 \\
\end{bmatrix}
$$

$$P(E_g) =1 - \sum_i z_{g,i} =1-(0+0+0.9504)$$

So the probability of at least one encounter $P(\text{at least one encounter during first 2 steps})$ = 4.96%

---

## 3. Sprinting & Idle Mechanics

One step takes one second. Let $v$ be the speed in tiles per second ($v = 0$ idle, $v = 1$ walking, $v > 1$ running), and let $m_i$ be the encounter chance per step while walking ($v = 1$).

$\text{if we want to travel }$ $v$ $\text{ tiles per second}$

$\text{Let } m_{run,i}$ be the encounter chance while running $v  > 1$ 

$$m_{\text{run},i} = m_i + (1-m_i)m_i + \dots + (1-m_i)^{v - 1}m_i $$

$$m_{\text{run},i}= m_i \sum_{k=0}^{v-1} (1-m_i)^k = m_i \frac{1-(1-m_i)^v}{1-(1-m_i)}$$

$$m_{\text{run},i}= 1 - (1-m_i)^v$$

#### Let's introduce: Idle state

The formula is: $$m_{idle,i} = m_i(1- c_i)^{t}$$

- $c_i$ is the **idle drop rate per second** of color $i \in \{\text{Green}, \text{Yellow}, \text{Red}\}$, with $0 \le c_i < 1$
- $t$ is number of seconds since the character stopped *(note:* t reset to 0 after player move)

At first, I derived the formula $m_i(1-c_i)^t$ because the moment you enter the idle state,$v = 0$, $t = 0$, the value of $m_i$ remains unchanged. 

$\quad$ so the whole formula looks like

$$m_{active,i}(v,t) = \begin{cases} 1-(1-m_i)^v & v>0 \\ m_i(1-c_i)^t & v=0 \end{cases}$$

Where 

- Walking is $v = 1$
- Running is $v > 1$
- Idle is $v = 0$

and the matrix looks like:

$$
A(v,t) = 
\begin{bmatrix}
m_{active,G} & 1-m_{active,G} & 0 \\
m_{active,Y} & 0 & 1-m_{active,Y} \\
m_{active,R} & 0 & 1-m_{active,R}
\end{bmatrix}
$$

---

now let's use the previous example

$\text{Define:}$

$$x_0 = \begin{bmatrix} 1 & 0 & 0 \end{bmatrix}$$

$v = \text{2 tiles per second}$

$\text{Let}$  $m_i$ ${=}$ $( 0.01, 0.04, 0.1)$

$\text{Let}$  $c_i$ ${=}$ $( 0.02, 0.03, 0.05)$

### 1. Walk one step, then run one step

*(note:* in [Section 2](#section2-example), $x_2 = x_0 A_{walk}^2$ is two steps of walking. In this section we walk one step and then run one step, so $x_2' = x_0 A_{walk} A_{run}$, *which is a different distribution)*

We start from

$$x_1 =\begin{bmatrix} 0.01 & 0.99 & 0 \end{bmatrix}$$

now you begin to run. ${A}$ changes the value from $m_{i}$ to $m_{run,i}$

$$x'_2 = x_1 \cdot A_{run}$$

$$
x'_2 = \begin{bmatrix} 0.01 & 0.99 & 0 \end{bmatrix}\times
\begin{bmatrix}
m_{run,G} & 1-m_{run,G} & 0 \\
m_{run,Y} & 0 & 1-m_{run,Y} \\
m_{run,R} & 0 & 1-m_{run,R}
\end{bmatrix}
$$

$$
x'_2= \begin{bmatrix} 0.01 & 0.99 & 0 \end{bmatrix}\times
\begin{bmatrix}
1-(1-m_G)^2 & (1-m_G)^2 & 0 \\
1-(1-m_Y)^2 & 0 & (1-m_Y)^2 \\
1-(1-m_R)^2 & 0 & (1-m_R)^2
\end{bmatrix}
$$

$$
x'_2 = \begin{bmatrix} 0.01 & 0.99 & 0 \end{bmatrix}\times
\begin{bmatrix} 1-(0.99)^2 & 0.99^2 & 0 \\
1-(0.96)^2 & 0 & 0.96^2 \\
1-(0.90)^2 & 0 & 0.90^2
\end{bmatrix}
$$

$$x'_2 = \begin{bmatrix} 0.01 & 0.99 & 0 \end{bmatrix}\times
\begin{bmatrix}
0.0199 & 0.9801 & 0 \\
0.0784 & 0 & 0.9216 \\
0.19& 0 & 0.81
\end{bmatrix}
$$

$$x'_2=\begin{bmatrix}0.077815 & 0.009801 & 0.912384\end{bmatrix}$$

$0.077815+0.009801+0.912384=1$

---

**Find the probability of an encounter on step 3 (if you keep running)** *(after walk 1 step* $x_{1}$ *run 1 step* $x^{\prime}_{2}$):

$P(E) = \sum_i m_{run,i}x'_{2,i}$

- $m_{run,G} \times x'_{2,G} = 0.0199 \cdot 0.077815 = 0.0015485185$
- $m_{run,Y} \times x'_{2,Y} = 0.0784 \cdot 0.009801 = 0.0007683984$
- $m_{run,R} \times x'_{2,R} = 0.19 \cdot 0.912384 = 0.17335296$

$P(E)=0.0015485185+0.0007683984+0.17335296 \approx$ 17.567%

**Find the probability of at least one encounter during the first two steps** *(walk once, then run once)*:

$P(E_g)= 1 - \sum_i z_{g,i}$

We know that $z_g = x_0C^g$ but now we have $C_{walk} \text{ and } C_{run}$

So the formula is $z_2 = x_0C_{walk}C_{run}$

$$
z_2=
\begin{bmatrix}
1 & 0 & 0 \\
\end{bmatrix}\times
\begin{bmatrix}
0 & 0.99 & 0 \\
0 & 0 & 0.96 \\
0 & 0 & 0.90
\end{bmatrix} \times
\begin{bmatrix}
0 & 0.9801 & 0 \\
0 & 0 & 0.9216 \\
0 & 0 & 0.81
\end{bmatrix}
$$

$$
z_2=
\begin{bmatrix}
0 & 0.99 & 0 \\
\end{bmatrix}\times
\begin{bmatrix}
0 & 0.9801 & 0 \\
0 & 0 & 0.9216 \\
0 & 0 & 0.81
\end{bmatrix}
$$

$$
z_2=
\begin{bmatrix}
0 & 0 & 0.912384 \\
\end{bmatrix}
$$

so $P(E_g) = 1 - (0 + 0 + 0.912384) =$ 8.7616%

---

### 2. Walk one step, then stop for 1 second

Here $`x''_{2} = x_{0} A_{\text{walk}} A_{\text{idle}}`$ We start from

$$x_1 =\begin{bmatrix} 0.01 & 0.99 & 0 \end{bmatrix}$$

at $v = 0, t = 1$

$$
A = \begin{bmatrix}
m_G(1-c_G)^t & 1 - (m_G(1-c_G)^t) & 0 \\
m_Y(1-c_Y)^t & 0 & 1 -(m_Y(1-c_Y)^t) \\
m_R(1-c_R)^t & 0 & 1-(m_R(1-c_R)^t)
\end{bmatrix}
$$

$$
A = \begin{bmatrix}
0.01(1-0.02)^1 & 1 - (0.01(1-0.02)^1) & 0 \\
0.04(1-0.03)^1 & 0 & 1 -(0.04(1-0.03)^1) \\
0.1(1-0.05)^1 & 0 & 1-(0.1(1-0.05)^1)
\end{bmatrix}
$$

now $A$ is 

$$
A = \begin{bmatrix}
0.0098 & 0.9902 & 0 \\
0.0388 & 0 & 0.9612 \\
0.095 & 0 & 0.905
\end{bmatrix}
$$

Next step multiply

$$
x_1 \times A = \begin{bmatrix} 0.01 & 0.99 & 0 \end{bmatrix}\times 
\begin{bmatrix}
0.0098 & 0.9902 & 0 \\
0.0388 & 0 & 0.9612 \\
0.095 & 0 & 0.905
\end{bmatrix}
$$

$$
x''_2 = x_1 \times A = \begin{bmatrix} 0.03851 & 0.009902 &0.951588 \end{bmatrix}
$$

---

**Find the probability of an encounter on step 3** *(after walk 1 step* $x_{1}$ *and stop for 1 second* $x^{\prime\prime}_{1}$):

We can either use **Law of Total Probability** or the **Expected Value formula** to find $P(E)$ after walking  one step and then stop for 1 second

*(note*: both methods give the same result because the overall probability is the average of encounter probability in each color)

$$P(E) = \sum_i P(E \mid i)\,P(i) = \sum_i m_{active,i}\, x_{g,i}$$

$$E(X) = \sum_x x \, P(X = x) \implies E(M)= \sum_i m_{active,i}x_{g,i}$$

translate to: The expected encounter probability equals the sum of each color's encounter probability times the probability of being in that color.

$$P(E) = x''_{2,G} \cdot m_{\text{idle},G} + x''_{2,Y} \cdot m_{\text{idle},Y} + x''_{2,R} \cdot m_{\text{idle},R}$$

at $v=0$ and Using the $t = 1$ drop rate:

$$P(E) \approx$$ 9.116%

**Find the probability of at least one encounter during the first two steps** *(walk once, then idle once)*:

$P(E_2) = 1 - \sum_i z_{2,i}$

where $z_2 = x_0C_{walk}C_{idle}$

$$
z_2=
\begin{bmatrix}
1 & 0 & 0 \\
\end{bmatrix}\times
\begin{bmatrix}
0 & 0.99 & 0 \\
0 & 0 & 0.96 \\
0 & 0 & 0.90
\end{bmatrix}_{C_{walk}}\times
\begin{bmatrix}
0 & 0.9902 & 0 \\
0 & 0 & 0.9612 \\
0 & 0 & 0.905
\end{bmatrix}_{C_{idle}}
$$

$$z_2 = \begin{bmatrix} 0 & 0 & 0.951588 \end{bmatrix}$$

so $P(E_2) = 1 - (0 + 0 + 0.951588) \approx$ 4.8412%

### Comparison

|               | $Green$  | $Yellow$ | $Red$    |
|:------------- |:--------:|:--------:|:--------:|
| $x_2(walk)$   | 0.0397   | 0.0099   | 0.9504   |
| $x'_2(run)$   | 0.077815 | 0.009801 | 0.912384 |
| $x''_2(idle)$ | 0.03851  | 0.009902 | 0.951588 |

|               | $P(E)$  | $P(E_2)$ |
|:------------- |:-------:|:--------:|
| $x_2(walk)$   | 9.5833% | 4.96%    |
| $x'_2(run)$   | 17.567% | 8.7616%  |
| $x''_2(idle)$ | 9.116%  | 4.8412%  |

---

## 4. Stationary and Limitation

according to **A Markov chain's state transition equation**
as we do 

$$x_{g+1} = x_g A,\quad x_g = x_0 A^g$$

in long-run behavior as $g$ grows, $x_g$ converges to **stationary distribution $\pi$**, which no longer changes:
Let $\pi_i, \text{where } i \in \{Green, Yellow, Red\}$

$$\pi A = \pi \text{ and } \pi_{G} + \pi_{Y} + \pi_{R} = 1$$

In daytime, let $m = (0.01, 0.04, 0.1)$.

$$
\begin{bmatrix} \pi_G & \pi_Y & \pi_R \end{bmatrix}
\begin{bmatrix}
0.01 & 0.99 & 0 \\
0.04 & 0 & 0.96 \\
0.1 & 0 & 0.90
\end{bmatrix}
$$

$$\pi A= \begin{bmatrix} 0.01\pi_G + 0.04\pi_Y + 0.1\pi_R & 0.99\pi_G & 0.96\pi_Y + 0.90\pi_R \end{bmatrix}$$

Now we can lay them out

$$
\begin{aligned}
\pi_G &= 0.01\pi_G + 0.04\pi_Y + 0.1\pi_R \\
\pi_Y &= 0.99\pi_G \\
\pi_R &= 0.96\pi_Y + 0.90\pi_R \\
\end{aligned}
$$

Make $\pi_R$ in terms of $\pi_G$

- $\pi_R = 0.96\pi_Y + 0.90\pi_R \Rightarrow\ 0.1\pi_R = 0.96\pi_Y \Rightarrow\ \pi_R = 9.6\pi_Y$
- $\pi_R = 9.504\pi_G$

then 

$$\pi_G(1 + 0.99 + 9.504) = 1 \;\Rightarrow\; \pi_G \approx 0.0870$$

Now we have

$$ \pi = 
\begin{bmatrix}
0.0870 & 0.0861 & 0.8269 \\
\end{bmatrix}
$$

**Find long-run expected encounters while walking**

$$E(X) = \sum_x x P(X = x)$$

$$E(M) = \sum_i m_i \pi_i$$

$$E(M) = \pi_G \cdot m_G + \pi_Y \cdot m_Y + \pi_R \cdot m_R$$

$$E(M)=0.0870(0.01)+0.0861(0.04)+0.8269(0.1)$$

$$E(M_{walk}) \approx  8.70\%$$


so at night with $\alpha = 2.5$ we get $m = (0.025,\ 0.1,\ 0.25)$.

|                        | Green  | Yellow | Red    | Battle rate $E(M)$ |
|:---------------------- |:------ |:------ |:------ |:------------------ |
| Day ($\alpha = 1$)     | 0.0870 | 0.0861 | 0.8269 | 8.70%              |
| Night ($\alpha = 2.5$) | 0.1823 | 0.1778 | 0.6400 | 18.23%             |

**notice that $\pi_G = E(M)$**

because every battle resets to **Green**, the stationary probability of $\pi_G$ equals the long-run tick encounter rate.

---

With a stationary distribution, we can find the **expected number of encounters per tile.**

As we know $E(M) = \text{encounter / second}$ let's call it  $E(M)_{tick}$

$$\frac{E(M)}{v} = \frac{\text{encounters / second}}{\text{tiles / second}} = \text{encounters per tile}$$

**long-run expected encounters per tile is**

$$E(M)_{tile} \approx \frac{8.70}{1}\% = E(M)_{tick}$$

which means that if you walk for 100 seconds, at $v = 1$, 100 seconds is 100 tiles, so both give 8.70 battles.

1 tick  = 1 second 

$$
E(M)_{N,tick} = N_{seconds} \cdot  P(E)
$$

$\text{ and }$

$$
E(M)_{N,tile} = N_{tiles} \cdot \frac{P(E)}{v}
$$

$E(M_{walk})_{100,tile} = 100 \times 8.70\% = 8.70 \text{ battles in 100 tiles}$

$E(M_{walk})_{100,tick} = 100 \times 8.70\% = 8.70 \text{ battles in 100 seconds}$

**Now let's calculate stationary distribution when $v = 2$**

$$
\begin{bmatrix} \pi_G & \pi_Y & \pi_R \end{bmatrix}
\begin{bmatrix}
0.0199 & 0.9801 & 0 \\
0.0784 & 0 & 0.9216 \\
0.19 & 0 & 0.81
\end{bmatrix}
$$

$$\pi A = \begin{bmatrix} 0.0199\pi_G +0.0784\pi_Y+0.19\pi_R & 0.9801\pi_G & 0.9216\pi_Y +0.81\pi_R \end{bmatrix}$$

|       | Green  | Yellow | Red    |
|:-----:|:------:|:------:|:------:|
| $\pi$ | 0.1485 | 0.1455 | 0.7060 |

$$E(M)_{tick} = 0.1485(0.0199) +0.1455(0.0784) +0.7060(0.19)$$

$$E(M_{run})_{tick} \approx 14.85\%$$

so we can find **long-run expected encounters per tile while running**

$$E(M_{run})_{tile} \approx \frac{14.85}{2}\% \approx 7.43\%$$

**WAIT**

**If you notice something**

|               | tick      | tile     |
| ------------- | --------- | -------- |
| $E(M_{walk})$ | $8.70\%$  | $8.70\%$ |
| $E(M_{run})$  | $14.85\%$ | $7.43\%$ |

**How come** 

$`E(M_{\text{run}})_{\text{tile}} \lt E(M_{\text{walk}})_{\text{tile}}`$

### Limitation

Let's use the number above as an example

suppose as we run for 100 seconds

the expected number of encounters in 100 seconds while running $(v = 2)$ is

$$E(M_{run})_{100,tick} = 100 \times 14.85\% = 14.85 \text{ battles in 100 seconds}$$

As you remember $v = \text{2 tiles per second}$ so you can convert seconds to tiles

$$E(M_{run})_{200,tile} = 100 \times 14.85\% = 14.85 \text{ battles in 200 tiles}$$

Now let's compare if you walk for 200 tiles

$$E(M_{walk})_{200,tile} = 200 \times 8.70\% = 17.4 \text{ battles in 200 tiles}$$

$$\frac{14.85}{200} <\frac{17.4}{200}$$

So basically, running is actually safer as you travel because it covers more tiles. To make running cost the player more than walking, we can choose any penalty to prevent the player from gaining advantages. 

**Such as**

- ambush risk while running
- stamina bar
- stronger enemies

---

## Conclusion

$\quad$ Creating a turn-based classic RPG's encounter mechanics inspired by Octopath Traveler 2 can be approximated by using a 3-state color-based Markov Chain $\{\text{Green}, \text{Yellow}, \text{Red}\}$, day/night multiplier $\alpha$, speed scaling $m_{run,i} = 1 - (1 - m_i)^v$, and idle decay factor $m_{idle,i} = m_i(1 - c_i)^t$. These factors deterministically update the risk of entering battle at each step. As $v = 2$ almost doubles the chance of encounter $(14.85\% \text{ vs. } 8.70\%)$, it also doubles the distance per tick, which results in running reducing the long-run expected encounters per tile from $8.70\% \text{ to } 7.43\%$. Running appears to have a lower encounter rate because the danger level increases once per second, regardless of how fast the player moves. Since running covers twice as many tiles as walking in the same amount of time, the danger level increases more slowly relative to the distance travelled. To keep walking fair compared to running, the game must add extra penalties when the player sprints.

## References

1. Square Enix / Acquire. (2023). *Octopath Traveler II* [Video game]. Square Enix. *(Inspiration for day/night and movement-based encounter pacing; the Markov chain model here is a simplified approximation.)*
