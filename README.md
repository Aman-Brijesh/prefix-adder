# Parameterized Brent–Kung Adder (SystemVerilog)

## Overview

This project implements a **parameterized Brent–Kung parallel-prefix adder** in SystemVerilog.
The design supports scalable operand widths (e.g., 8, 16, 32, 64 bits) using a structural prefix tree that computes carries in **log₂(WIDTH)** stages.

A self-checking testbench is included to verify correctness using randomized and directed test vectors.

---

## Features

- Parameterized data width (`WIDTH`)
- Logarithmic carry computation depth
- Fully synthesizable structural design
- Modular prefix components

---

## Architecture

The Brent–Kung adder computes carries using a **parallel-prefix tree** followed by carry distribution and sum generation.

### Pipeline Stages

```
Stage 0: Bit Generate / Propagate
Stage 1: Distance 1
Stage 2: Distance 2
Stage 3: Distance 4
Stage 4: Distance 8
Stage 5: Distance 16
Carry Distribution
Final Sum
```

General rule:

```
Number of stages = log2(WIDTH)
```

Example:

```
WIDTH = 32
STAGES = 5
```

---

## Module Structure

### 1) `genpop`

Computes bit-level generate and propagate signals.

```
G = A & B
P = A ^ B
```

---

### 2) `prefixCell`

Combines two ranges of generate/propagate signals.

```
Gout = Gk | (Pk & Gj)
Pout = Pk & Pj
```

Used in the prefix tree.

---

### 3) `greyCell`

Computes carry output only.

```
Gout = Gk | (Pk & Gj)
```

Used during carry propagation.

---

### 4) `brentkung8` (parameterized)

Main adder module.

Key parameters:

```
parameter int WIDTH = 32
```

Derived parameter:

```
localparam int STAGES = $clog2(WIDTH)
```

---

## Signals

```
G_stage[s][i]  Generate signal at stage s
P_stage[s][i]  Propagate signal at stage s
C[i]            Carry signals
Sum[i]          Final sum output
Cout            Final carry output
```

---

## How the Prefix Tree Works

Each stage increases the carry knowledge range.

```
distance = 2^(stage-1)
span     = 2^stage
```

A prefix cell is placed when:

```
index % span == span - 1
```

Connection rule:

```
i  =  i - distance
```

---

## Final Arithmetic

```
C[0] = Cin

C[i+1] = G | (P & C[i])

Sum[i] = P[i] ^ C[i]

Cout = C[WIDTH]
```

---
