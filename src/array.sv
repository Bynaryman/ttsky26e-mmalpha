// Generated operator bodies from CIRCT f3dc563e7. See the design notes in README.md.

module e4m3_mul_w8_l5(
  input        clk,
               reset,
  input  [7:0] a,
               b,
  output [7:0] y
);

  wire        _GEN = a[2:0] == 3'h0;
  wire        _GEN_0 = b[2:0] == 3'h0;
  wire        _GEN_1 = a[6:3] == 4'h0;
  wire        _GEN_2 = b[6:3] == 4'h0;
  wire        _GEN_3 = _GEN_1 & _GEN;
  wire        _GEN_4 = _GEN_2 & _GEN_0;
  wire        _GEN_5 = &(a[6:3]);
  wire        _GEN_6 = &(b[6:3]);
  wire        _GEN_7 = _GEN_5 & _GEN;
  wire        _GEN_8 = _GEN_6 & _GEN_0;
  wire        _GEN_9 = ~_GEN_1;
  wire        _GEN_10 = ~_GEN_2;
  wire [1:0]  _GEN_11 =
    _GEN_5 & ~_GEN | _GEN_6 & ~_GEN_0 | _GEN_7 & _GEN_4 | _GEN_3 & _GEN_8
      ? 2'h3
      : (_GEN_7 | _GEN_8) & ~_GEN_3 & ~_GEN_4
          ? 2'h2
          : {1'h0, ~((_GEN_3 | _GEN_4) & ~_GEN_7 & ~_GEN_8)};
  wire [5:0]  _GEN_12 = {2'h0, b[6:3]};
  wire [5:0]  _GEN_13 = {2'h0, a[6:3]};
  wire [7:0]  _GEN_14 = {4'h0, _GEN_10, b[2:0]};
  wire [7:0]  _GEN_15 = {4'h0, _GEN_9, a[2:0]};
  wire [7:0]  _GEN_16 = {4'h0, {4{_GEN_14[0]}} & _GEN_15[3:0]};
  wire [8:0]  _GEN_17 = {{4'h0, {4{_GEN_14[1]}} & _GEN_15[3:0]}, 1'h0};
  wire [7:0]  _GEN_18 = _GEN_17[7:0];
  wire [9:0]  _GEN_19 = {{4'h0, {4{_GEN_14[2]}} & _GEN_15[3:0]}, 2'h0};
  wire [7:0]  _GEN_20 = _GEN_19[7:0];
  wire [10:0] _GEN_21 = {{4'h0, {4{_GEN_14[3]}} & _GEN_15[3:0]}, 3'h0};
  wire [7:0]  _GEN_22 = _GEN_21[7:0];
  wire [11:0] _GEN_23 = {{4'h0, {4{_GEN_14[4]}} & _GEN_15[3:0]}, 4'h0};
  wire [7:0]  _GEN_24 = _GEN_23[7:0];
  wire [12:0] _GEN_25 = {{4'h0, {4{_GEN_14[5]}} & _GEN_15[3:0]}, 5'h0};
  wire [7:0]  _GEN_26 = _GEN_25[7:0];
  wire [13:0] _GEN_27 = {{4'h0, {4{_GEN_14[6]}} & _GEN_15[3:0]}, 6'h0};
  wire [7:0]  _GEN_28 = _GEN_27[7:0];
  wire [14:0] _GEN_29 = {{4'h0, {4{_GEN_14[7]}} & _GEN_15[3:0]}, 7'h0};
  wire [7:0]  _GEN_30 = _GEN_29[7:0];
  wire        _GEN_31 = _GEN_22[3] ^ _GEN_20[3];
  wire        _GEN_32 = _GEN_31 ^ _GEN_16[3];
  wire        _GEN_33 = _GEN_22[3] & _GEN_20[3] | _GEN_31 & _GEN_16[3];
  wire        _GEN_34 = _GEN_24[4] ^ _GEN_22[4];
  wire        _GEN_35 = _GEN_34 ^ _GEN_18[4];
  wire        _GEN_36 = _GEN_24[4] & _GEN_22[4] | _GEN_34 & _GEN_18[4];
  wire        _GEN_37 = _GEN_26[5] ^ _GEN_24[5];
  wire        _GEN_38 = _GEN_37 ^ _GEN_20[5];
  wire        _GEN_39 = _GEN_26[5] & _GEN_24[5] | _GEN_37 & _GEN_20[5];
  wire        _GEN_40 = _GEN_28[6] ^ _GEN_26[6];
  wire        _GEN_41 = _GEN_40 ^ _GEN_22[6];
  wire        _GEN_42 = _GEN_20[2] ^ _GEN_18[2];
  wire        _GEN_43 = _GEN_20[4] ^ _GEN_35;
  wire        _GEN_44 = _GEN_22[5] ^ _GEN_38;
  wire        _GEN_45 = _GEN_24[6] ^ _GEN_41;
  wire [7:0]  _GEN_46 =
    {_GEN_24[6] & _GEN_41 | _GEN_45 & _GEN_39,
     _GEN_22[5] & _GEN_38 | _GEN_44 & _GEN_36,
     _GEN_20[4] & _GEN_35 | _GEN_43 & _GEN_33,
     _GEN_18[3] & _GEN_32,
     _GEN_20[2] & _GEN_18[2] | _GEN_42 & _GEN_16[2],
     _GEN_42 ^ _GEN_16[2],
     _GEN_16[1],
     _GEN_16[0]};
  wire [7:0]  _GEN_47 =
    {_GEN_26[7] ^ _GEN_30[7] ^ _GEN_28[7] ^ _GEN_24[7]
       ^ (_GEN_28[6] & _GEN_26[6] | _GEN_40 & _GEN_22[6]),
     _GEN_45 ^ _GEN_39,
     _GEN_44 ^ _GEN_36,
     _GEN_43 ^ _GEN_33,
     _GEN_18[3] ^ _GEN_32,
     1'h0,
     _GEN_18[1],
     1'h0};
  wire [4:0]  _GEN_48 = {1'h0, _GEN_46[3:0]} + {1'h0, _GEN_47[3:0]};
  wire [4:0]  _GEN_49 = {1'h0, _GEN_46[7:4]} + {1'h0, _GEN_47[7:4]};
  wire [7:0]  _GEN_50 = {_GEN_49[3:0] + {3'h0, _GEN_48[4]}, _GEN_48[3:0]};
  wire        _GEN_51 = ~(_GEN_12[0]);
  wire        _GEN_52 = ~(_GEN_12[1]);
  wire        _GEN_53 = ~(_GEN_12[3]);
  wire [5:0]  _GEN_54 =
    {1'h1,
     _GEN_12[3] | _GEN_53 & _GEN_13[3],
     _GEN_12[2] & _GEN_13[2],
     _GEN_12[1] | _GEN_52 & _GEN_13[1],
     _GEN_12[0] | _GEN_51 & _GEN_13[0],
     _GEN_51 ^ _GEN_13[0]};
  wire [5:0]  _GEN_55 =
    {1'h0,
     1'h1,
     _GEN_53 ^ _GEN_13[3],
     _GEN_12[2] ^ _GEN_13[2],
     _GEN_52 ^ _GEN_13[1],
     1'h0};
  wire [4:0]  _GEN_56 = {1'h0, _GEN_54[3:0]} + {1'h0, _GEN_55[3:0]};
  wire [2:0]  _GEN_57 = {1'h0, _GEN_54[5:4]} + {1'h0, _GEN_55[5:4]};
  wire [5:0]  _GEN_58 = {_GEN_57[1:0] + {1'h0, _GEN_56[4]}, _GEN_56[3:0]};
  wire [5:0]  _GEN_59 = ~{5'h0, ~_GEN_5 & _GEN_9};
  wire        _GEN_60 = ~(_GEN_59[0]);
  wire [5:0]  _GEN_61 =
    {_GEN_59[4] & _GEN_58[4],
     _GEN_59[3] & _GEN_58[3],
     _GEN_59[2] & _GEN_58[2],
     _GEN_59[1] & _GEN_58[1],
     _GEN_59[0] | _GEN_60 & _GEN_58[0],
     _GEN_60 ^ _GEN_58[0]};
  wire [5:0]  _GEN_62 =
    {_GEN_59[5] ^ _GEN_58[5],
     _GEN_59[4] ^ _GEN_58[4],
     _GEN_59[3] ^ _GEN_58[3],
     _GEN_59[2] ^ _GEN_58[2],
     _GEN_59[1] ^ _GEN_58[1],
     1'h0};
  wire [4:0]  _GEN_63 = {1'h0, _GEN_61[3:0]} + {1'h0, _GEN_62[3:0]};
  wire [2:0]  _GEN_64 = {1'h0, _GEN_61[5:4]} + {1'h0, _GEN_62[5:4]};
  wire [5:0]  _GEN_65 = {_GEN_64[1:0] + {1'h0, _GEN_63[4]}, _GEN_63[3:0]};
  wire [5:0]  _GEN_66 = ~{5'h0, ~_GEN_6 & _GEN_10};
  wire        _GEN_67 = ~(_GEN_66[0]);
  wire [5:0]  _GEN_68 =
    {_GEN_66[4] & _GEN_65[4],
     _GEN_66[3] & _GEN_65[3],
     _GEN_66[2] & _GEN_65[2],
     _GEN_66[1] & _GEN_65[1],
     _GEN_66[0] | _GEN_67 & _GEN_65[0],
     _GEN_67 ^ _GEN_65[0]};
  wire [5:0]  _GEN_69 =
    {_GEN_66[5] ^ _GEN_65[5],
     _GEN_66[4] ^ _GEN_65[4],
     _GEN_66[3] ^ _GEN_65[3],
     _GEN_66[2] ^ _GEN_65[2],
     _GEN_66[1] ^ _GEN_65[1],
     1'h0};
  wire [4:0]  _GEN_70 = {1'h0, _GEN_68[3:0]} + {1'h0, _GEN_69[3:0]};
  wire [2:0]  _GEN_71 = {1'h0, _GEN_68[5:4]} + {1'h0, _GEN_69[5:4]};
  wire [5:0]  _GEN_72 = {_GEN_71[1:0] + {1'h0, _GEN_70[4]}, _GEN_70[3:0]};
  wire        _GEN_73 = _GEN_50[7:4] == 4'h0 & _GEN_50[3:0] == 4'h0;
  wire [6:0]  _GEN_74 = _GEN_73 ? 7'h7F : _GEN_50[7:1];
  reg  [3:0]  pipe_0;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_0 <= 4'h0;
    else
      pipe_0 <= _GEN_74[6:3];
  end
  wire        _GEN_75 = pipe_0 == 4'h0;
  reg  [2:0]  pipe_1;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_1 <= 3'h0;
    else
      pipe_1 <= _GEN_74[2:0];
  end
  reg  [2:0]  pipe_2;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_2 <= 3'h0;
    else
      pipe_2 <= _GEN_74[6:4];
  end
  wire [2:0]  _GEN_76 = _GEN_75 ? pipe_1 : pipe_2;
  reg         pipe_3;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_3 <= 1'h0;
    else
      pipe_3 <= _GEN_73;
  end
  wire [5:0]  _GEN_77 =
    {2'h0,
     {pipe_3,
      _GEN_75,
      _GEN_76 == 3'h0
        ? 2'h3
        : _GEN_76 == 3'h1 ? 2'h2 : _GEN_76 == 3'h2 ? 2'h1 : {1'h0, _GEN_76 == 3'h3}}
       - 4'h1};
  wire [5:0]  _GEN_78 = ~_GEN_77;
  wire        _GEN_79 = ~(_GEN_78[0]);
  reg         pipe_4;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_4 <= 1'h0;
    else
      pipe_4 <= _GEN_72[0];
  end
  reg         pipe_5;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_5 <= 1'h0;
    else
      pipe_5 <= _GEN_72[1];
  end
  reg         pipe_6;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_6 <= 1'h0;
    else
      pipe_6 <= _GEN_72[2];
  end
  reg         pipe_7;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_7 <= 1'h0;
    else
      pipe_7 <= _GEN_72[3];
  end
  reg         pipe_8;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_8 <= 1'h0;
    else
      pipe_8 <= _GEN_72[4];
  end
  reg         pipe_9;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_9 <= 1'h0;
    else
      pipe_9 <= _GEN_72[5];
  end
  wire [5:0]  _GEN_80 =
    {_GEN_78[4] & pipe_8,
     _GEN_78[3] & pipe_7,
     _GEN_78[2] & pipe_6,
     _GEN_78[1] & pipe_5,
     _GEN_78[0] | _GEN_79 & pipe_4,
     _GEN_79 ^ pipe_4};
  wire [5:0]  _GEN_81 =
    {_GEN_78[5] ^ pipe_9,
     _GEN_78[4] ^ pipe_8,
     _GEN_78[3] ^ pipe_7,
     _GEN_78[2] ^ pipe_6,
     _GEN_78[1] ^ pipe_5,
     1'h0};
  reg  [4:0]  pipe_10;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_10 <= 5'h0;
    else
      pipe_10 <= {1'h0, _GEN_80[3:0]};
  end
  reg  [4:0]  pipe_11;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_11 <= 5'h0;
    else
      pipe_11 <= {1'h0, _GEN_81[3:0]};
  end
  wire [4:0]  _GEN_82 = pipe_10 + pipe_11;
  reg  [2:0]  pipe_12;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_12 <= 3'h0;
    else
      pipe_12 <= {1'h0, _GEN_80[5:4]};
  end
  reg  [2:0]  pipe_13;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_13 <= 3'h0;
    else
      pipe_13 <= {1'h0, _GEN_81[5:4]};
  end
  wire [2:0]  _GEN_83 = pipe_12 + pipe_13;
  wire [5:0]  _GEN_84 = {_GEN_83[1:0] + {1'h0, _GEN_82[4]}, _GEN_82[3:0]};
  wire        _GEN_85 = ~(_GEN_84[5]);
  reg  [5:0]  pipe_14;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_14 <= 6'h0;
    else
      pipe_14 <= _GEN_77;
  end
  reg  [5:0]  pipe_15;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_15 <= 6'h0;
    else
      pipe_15 <= _GEN_72;
  end
  reg  [5:0]  pipe_16;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_16 <= 6'h0;
    else
      pipe_16 <= pipe_15;
  end
  wire [5:0]  _GEN_86 = _GEN_85 ? pipe_14 : pipe_16;
  wire [4:0]  _GEN_87 = _GEN_84[4:0];
  reg         pipe_17;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_17 <= 1'h0;
    else
      pipe_17 <= _GEN_50[7];
  end
  reg         pipe_18;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_18 <= 1'h0;
    else
      pipe_18 <= pipe_17;
  end
  wire [3:0]  _GEN_88 =
    pipe_18
      ? 4'h1
      : _GEN_85 & ~(_GEN_87[4] == 1'h0 & _GEN_87[3:0] == 4'h0)
          ? _GEN_86[3:0] + 4'h2
          : _GEN_86[3:0] + 4'h1;
  reg  [7:0]  pipe_19;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_19 <= 8'h0;
    else
      pipe_19 <= {_GEN_50[6:0], 1'h0};
  end
  reg  [7:0]  pipe_20;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_20 <= 8'h0;
    else
      pipe_20 <= pipe_19;
  end
  reg  [7:0]  pipe_21;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_21 <= 8'h0;
    else
      pipe_21 <= _GEN_50;
  end
  reg  [7:0]  pipe_22;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_22 <= 8'h0;
    else
      pipe_22 <= pipe_21;
  end
  wire [7:0]  _GEN_89 = _GEN_88[0] ? pipe_20 : pipe_22;
  wire [7:0]  _GEN_90 = _GEN_88[1] ? {_GEN_89[5:0], 2'h0} : _GEN_89;
  reg         pipe_23;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_23 <= 1'h0;
    else
      pipe_23 <= _GEN_88[3];
  end
  reg  [7:0]  pipe_24;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_24 <= 8'h0;
    else
      pipe_24 <= _GEN_88[2] ? {_GEN_90[3:0], 4'h0} : _GEN_90;
  end
  wire [7:0]  _GEN_91 = pipe_23 ? 8'h0 : pipe_24;
  reg  [4:0]  pipe_25;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_25 <= 5'h0;
    else
      pipe_25 <= {1'h0, _GEN_72[3:0]};
  end
  wire [4:0]  _GEN_92 = pipe_25 + 5'h1;
  reg  [2:0]  pipe_26;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_26 <= 3'h0;
    else
      pipe_26 <= {1'h0, _GEN_72[5:4]};
  end
  wire [2:0]  _GEN_93 = pipe_26 + 3'h0;
  reg         pipe_27;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_27 <= 1'h0;
    else
      pipe_27 <= _GEN_72[5];
  end
  wire [5:0]  _GEN_94 = ~_GEN_86;
  wire        _GEN_95 = ~(_GEN_94[0]);
  reg         pipe_28;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_28 <= 1'h0;
    else
      pipe_28 <= _GEN_72[0];
  end
  reg         pipe_29;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_29 <= 1'h0;
    else
      pipe_29 <= pipe_28;
  end
  reg         pipe_30;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_30 <= 1'h0;
    else
      pipe_30 <= _GEN_72[1];
  end
  reg         pipe_31;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_31 <= 1'h0;
    else
      pipe_31 <= pipe_30;
  end
  reg         pipe_32;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_32 <= 1'h0;
    else
      pipe_32 <= _GEN_72[2];
  end
  reg         pipe_33;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_33 <= 1'h0;
    else
      pipe_33 <= pipe_32;
  end
  reg         pipe_34;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_34 <= 1'h0;
    else
      pipe_34 <= _GEN_72[3];
  end
  reg         pipe_35;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_35 <= 1'h0;
    else
      pipe_35 <= pipe_34;
  end
  reg         pipe_36;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_36 <= 1'h0;
    else
      pipe_36 <= _GEN_72[4];
  end
  reg         pipe_37;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_37 <= 1'h0;
    else
      pipe_37 <= pipe_36;
  end
  reg         pipe_38;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_38 <= 1'h0;
    else
      pipe_38 <= _GEN_72[5];
  end
  reg         pipe_39;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_39 <= 1'h0;
    else
      pipe_39 <= pipe_38;
  end
  wire [5:0]  _GEN_96 =
    {_GEN_94[4] & pipe_37,
     _GEN_94[3] & pipe_35,
     _GEN_94[2] & pipe_33,
     _GEN_94[1] & pipe_31,
     _GEN_94[0] | _GEN_95 & pipe_29,
     _GEN_95 ^ pipe_29};
  wire [5:0]  _GEN_97 =
    {_GEN_94[5] ^ pipe_39,
     _GEN_94[4] ^ pipe_37,
     _GEN_94[3] ^ pipe_35,
     _GEN_94[2] ^ pipe_33,
     _GEN_94[1] ^ pipe_31,
     1'h0};
  wire [4:0]  _GEN_98 = {1'h0, _GEN_96[3:0]} + {1'h0, _GEN_97[3:0]};
  wire [2:0]  _GEN_99 = {1'h0, _GEN_96[5:4]} + {1'h0, _GEN_97[5:4]};
  reg         pipe_40;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_40 <= 1'h0;
    else
      pipe_40 <= ~pipe_27;
  end
  reg  [5:0]  pipe_41;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_41 <= 6'h0;
    else
      pipe_41 <= {_GEN_93[1:0] + {1'h0, _GEN_92[4]}, _GEN_92[3:0]};
  end
  reg  [5:0]  pipe_42;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_42 <= 6'h0;
    else
      pipe_42 <=
        pipe_18
          ? pipe_41
          : pipe_40 ? {_GEN_99[1:0] + {1'h0, _GEN_98[4]}, _GEN_98[3:0]} : pipe_16;
  end
  wire [8:0]  _GEN_100 = {pipe_42, _GEN_91[7:5]};
  wire [8:0]  _GEN_101 =
    {8'h0, _GEN_91[4] & ((|(_GEN_91[3:0])) & ~(_GEN_91[5]) | _GEN_91[5])};
  wire [4:0]  _GEN_102 = {1'h0, _GEN_100[3:0]} + {1'h0, _GEN_101[3:0]};
  wire [4:0]  _GEN_103 = {1'h0, _GEN_100[7:4]} + {1'h0, _GEN_101[7:4]};
  wire [1:0]  _GEN_104 = {1'h0, _GEN_100[8]} + {1'h0, _GEN_101[8]};
  wire [8:0]  _GEN_105 =
    {_GEN_104[0] + (_GEN_103[4] | (&(_GEN_100[7:4] ^ _GEN_101[7:4])) & _GEN_102[4]),
     _GEN_103[3:0] + {3'h0, _GEN_102[4]},
     _GEN_102[3:0]};
  reg         pipe_43;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_43 <= 1'h0;
    else
      pipe_43 <=
        (&(_GEN_105[8:7])) | _GEN_105[8:7] == 2'h2 | _GEN_105[8] == 1'h0
        & _GEN_105[7:4] == 4'h0 & _GEN_105[3:0] == 4'h0;
  end
  reg  [1:0]  pipe_44;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_44 <= 2'h0;
    else
      pipe_44 <= _GEN_105[8:7] == 2'h1 | (&(_GEN_105[6:3])) ? 2'h2 : 2'h1;
  end
  reg         pipe_45;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_45 <= 1'h0;
    else
      pipe_45 <= (&_GEN_11) | _GEN_11 == 2'h2 | _GEN_11 == 2'h0;
  end
  reg         pipe_46;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_46 <= 1'h0;
    else
      pipe_46 <= pipe_45;
  end
  reg         pipe_47;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_47 <= 1'h0;
    else
      pipe_47 <= pipe_46;
  end
  reg         pipe_48;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_48 <= 1'h0;
    else
      pipe_48 <= pipe_47;
  end
  reg  [1:0]  pipe_49;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_49 <= 2'h0;
    else
      pipe_49 <= _GEN_11;
  end
  reg  [1:0]  pipe_50;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_50 <= 2'h0;
    else
      pipe_50 <= pipe_49;
  end
  reg  [1:0]  pipe_51;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_51 <= 2'h0;
    else
      pipe_51 <= pipe_50;
  end
  reg  [1:0]  pipe_52;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_52 <= 2'h0;
    else
      pipe_52 <= pipe_51;
  end
  wire [1:0]  _GEN_106 = pipe_48 ? pipe_52 : pipe_43 ? 2'h0 : pipe_44;
  wire [15:0] _GEN_107 = {4'hF, 4'hF, _GEN_105[6:3], 4'h0};
  reg  [3:0]  pipe_53;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_53 <= 4'h0;
    else
      pipe_53 <= _GEN_107[15:12];
  end
  reg  [3:0]  pipe_54;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_54 <= 4'h0;
    else
      pipe_54 <= _GEN_107[11:8];
  end
  reg  [3:0]  pipe_55;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_55 <= 4'h0;
    else
      pipe_55 <= _GEN_107[7:4];
  end
  reg  [3:0]  pipe_56;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_56 <= 4'h0;
    else
      pipe_56 <= _GEN_107[3:0];
  end
  reg  [2:0]  pipe_57;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_57 <= 3'h0;
    else
      pipe_57 <= _GEN_105[2:0];
  end
  wire [5:0]  _GEN_108 = ~pipe_15;
  wire [5:0]  _GEN_109 =
    {_GEN_108[5], _GEN_108[4], _GEN_108[3], _GEN_108[1], 1'h1, _GEN_108[0]};
  wire [5:0]  _GEN_110 = {1'h0, 1'h0, 1'h0, _GEN_108[2], ~(_GEN_108[1]), 1'h0};
  wire [4:0]  _GEN_111 = {1'h0, _GEN_109[3:0]} + {1'h0, _GEN_110[3:0]};
  wire [2:0]  _GEN_112 = {1'h0, _GEN_109[5:4]} + {1'h0, _GEN_110[5:4]};
  wire [5:0]  _GEN_113 = {_GEN_112[1:0] + {1'h0, _GEN_111[4]}, _GEN_111[3:0]};
  wire [3:0]  _GEN_114 = (|(_GEN_113[5:3])) ? 4'h8 : _GEN_113[3:0];
  reg         pipe_58;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_58 <= 1'h0;
    else
      pipe_58 <= ~(_GEN_50[7:4] == 4'h0 & _GEN_50[3:0] == 4'h0);
  end
  wire [7:0]  _GEN_115 = ~(_GEN_114[3]) ? pipe_21 : 8'h0;
  wire [7:0]  _GEN_116 = ~(_GEN_114[2]) ? _GEN_115 : {4'h0, _GEN_115[7:4]};
  wire [5:0]  _GEN_117 = ~(_GEN_114[1]) ? _GEN_116[5:0] : _GEN_116[7:2];
  wire [4:0]  _GEN_118 = ~(_GEN_114[0]) ? _GEN_117[4:0] : _GEN_117[5:1];
  reg         pipe_59;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_59 <= 1'h0;
    else
      pipe_59 <= _GEN_118[1];
  end
  reg         pipe_60;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_60 <= 1'h0;
    else
      pipe_60 <= _GEN_117[0] & _GEN_114[0];
  end
  reg         pipe_61;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_61 <= 1'h0;
    else
      pipe_61 <= (|(_GEN_116[1:0])) & _GEN_114[1];
  end
  reg         pipe_62;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_62 <= 1'h0;
    else
      pipe_62 <= (|(_GEN_115[3:0])) & _GEN_114[2];
  end
  reg         pipe_63;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_63 <= 1'h0;
    else
      pipe_63 <= pipe_58 & _GEN_114[3];
  end
  reg         pipe_64;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_64 <= 1'h0;
    else
      pipe_64 <= _GEN_118[0];
  end
  reg  [3:0]  pipe_65;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_65 <= 4'h0;
    else
      pipe_65 <= _GEN_118[4:1];
  end
  reg         pipe_66;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_66 <= 1'h0;
    else
      pipe_66 <= ~(_GEN_50[7]);
  end
  reg         pipe_67;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_67 <= 1'h0;
    else
      pipe_67 <= pipe_66;
  end
  reg  [3:0]  pipe_68;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_68 <= 4'h0;
    else
      pipe_68 <= _GEN_72[3:0];
  end
  reg  [1:0]  pipe_69;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_69 <= 2'h0;
    else
      pipe_69 <= _GEN_72[5:4];
  end
  reg         pipe_70;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_70 <= 1'h0;
    else
      pipe_70 <= pipe_27;
  end
  reg         pipe_71;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_71 <= 1'h0;
    else
      pipe_71 <= pipe_69 == 2'h0 & pipe_68 == 4'h0;
  end
  reg         pipe_72;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_72 <= 1'h0;
    else
      pipe_72 <= _GEN_11 == 2'h1;
  end
  reg         pipe_73;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_73 <= 1'h0;
    else
      pipe_73 <= pipe_72;
  end
  reg         pipe_74;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_74 <= 1'h0;
    else
      pipe_74 <=
        (pipe_70 | pipe_71 | pipe_67
         & (_GEN_84[5] | _GEN_84[5:4] == 2'h0 & _GEN_84[3:0] == 4'h0)) & pipe_73;
  end
  reg         pipe_75;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_75 <= 1'h0;
    else
      pipe_75 <= pipe_74;
  end
  reg  [6:0]  pipe_76;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_76 <= 7'h0;
    else
      pipe_76 <=
        {3'h0,
         pipe_65 + {3'h0, pipe_64 & (pipe_59 | pipe_60 | pipe_61 | pipe_62 | pipe_63)}};
  end
  reg  [6:0]  pipe_77;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_77 <= 7'h0;
    else
      pipe_77 <= pipe_76;
  end
  wire [6:0]  _GEN_119 =
    pipe_75
      ? pipe_77
      : {_GEN_106[1]
           ? (_GEN_106[0] ? pipe_53 : pipe_54)
           : _GEN_106[0] ? pipe_55 : pipe_56,
         _GEN_106 == 2'h0 | _GEN_106 == 2'h2 ? 3'h0 : (&_GEN_106) ? 3'h1 : pipe_57};
  reg         pipe_78;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_78 <= 1'h0;
    else
      pipe_78 <= a[7] ^ b[7];
  end
  reg         pipe_79;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_79 <= 1'h0;
    else
      pipe_79 <= pipe_78;
  end
  reg         pipe_80;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_80 <= 1'h0;
    else
      pipe_80 <= pipe_79;
  end
  reg         pipe_81;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_81 <= 1'h0;
    else
      pipe_81 <= pipe_80;
  end
  reg  [7:0]  pipe_82;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_82 <= 8'h0;
    else
      pipe_82 <= (&(_GEN_119[6:3])) & (|(_GEN_119[2:0])) ? 8'h7C : {pipe_81, _GEN_119};
  end
  assign y = pipe_82;
endmodule

module e4m3_add_w8_l4(
  input        clk,
               reset,
  input  [7:0] a,
               b,
  output [7:0] y
);

  wire [6:0] _a_6to0 = a[6:0];
  wire [6:0] _b_6to0 = b[6:0];
  wire [4:0] _GEN = {1'h0, b[6:3]};
  wire [4:0] _GEN_0 = {1'h0, a[6:3]};
  wire [4:0] _GEN_1 = ~_GEN;
  wire       _GEN_2 = ~(_GEN_1[0]);
  wire [4:0] _GEN_3 =
    {_GEN_1[3] & _GEN_0[3],
     _GEN_1[2] & _GEN_0[2],
     _GEN_1[1] & _GEN_0[1],
     _GEN_1[0] | _GEN_2 & _GEN_0[0],
     _GEN_2 ^ _GEN_0[0]};
  wire [4:0] _GEN_4 =
    {_GEN_1[4],
     _GEN_1[3] ^ _GEN_0[3],
     _GEN_1[2] ^ _GEN_0[2],
     _GEN_1[1] ^ _GEN_0[1],
     1'h0};
  wire [4:0] _GEN_5 = {1'h0, _GEN_3[3:0]} + {1'h0, _GEN_4[3:0]};
  wire [1:0] _GEN_6 = {1'h0, _GEN_3[4]} + {1'h0, _GEN_4[4]};
  wire [4:0] _GEN_7 = ~_GEN_0;
  wire       _GEN_8 = ~(_GEN_7[0]);
  wire [4:0] _GEN_9 =
    {_GEN_7[3] & _GEN[3],
     _GEN_7[2] & _GEN[2],
     _GEN_7[1] & _GEN[1],
     _GEN_7[0] | _GEN_8 & _GEN[0],
     _GEN_8 ^ _GEN[0]};
  wire [4:0] _GEN_10 =
    {_GEN_7[4], _GEN_7[3] ^ _GEN[3], _GEN_7[2] ^ _GEN[2], _GEN_7[1] ^ _GEN[1], 1'h0};
  wire [4:0] _GEN_11 = {1'h0, _GEN_9[3:0]} + {1'h0, _GEN_10[3:0]};
  wire [1:0] _GEN_12 = {1'h0, _GEN_9[4]} + {1'h0, _GEN_10[4]};
  wire       _GEN_13 = _a_6to0[6:4] == _b_6to0[6:4];
  wire       _GEN_14 =
    _a_6to0[6:4] > _b_6to0[6:4] | _GEN_13 & _a_6to0[3:0] > _b_6to0[3:0] | _GEN_13
    & _a_6to0[3:0] == _b_6to0[3:0];
  wire [7:0] _GEN_15 = _GEN_14 ? a : b;
  wire [7:0] _GEN_16 = _GEN_14 ? b : a;
  wire [4:0] _GEN_17 =
    _GEN_14
      ? {_GEN_6[0] + _GEN_5[4], _GEN_5[3:0]}
      : {_GEN_12[0] + _GEN_11[4], _GEN_11[3:0]};
  wire [3:0] _GEN_18 = _GEN_15[6:3];
  wire       _GEN_19 = _GEN_15[7] ^ _GEN_16[7];
  wire       _GEN_20 = _GEN_18 == 4'h0;
  wire       _GEN_21 = _GEN_16[6:3] == 4'h0;
  wire       _GEN_22 = &_GEN_18;
  wire       _GEN_23 = &(_GEN_16[6:3]);
  wire       _GEN_24 = _GEN_15[2:0] == 3'h0;
  wire       _GEN_25 = _GEN_16[2:0] == 3'h0;
  wire       _GEN_26 = _GEN_22 & _GEN_24;
  wire       _GEN_27 = _GEN_23 & _GEN_25;
  wire       _GEN_28 =
    _GEN_22 & ~_GEN_24 | _GEN_23 & ~_GEN_25 | _GEN_26 & _GEN_27 & _GEN_19;
  wire       _GEN_29 = ~_GEN_20;
  wire       _GEN_30 = ~_GEN_21;
  wire       _GEN_31 = _GEN_17[4] == 1'h0;
  wire [2:0] _GEN_32 =
    ~(_GEN_17[4] > 1'h0 | _GEN_31 & _GEN_17[3:0] > 4'h6 | _GEN_31 & _GEN_17[3:0] == 4'h6)
      ? _GEN_17[2:0]
      : 3'h6;
  wire [2:0] _GEN_33 = ~{2'h0, _GEN_21 & _GEN_29};
  wire       _GEN_34 = ~(_GEN_33[0]);
  wire [2:0] _GEN_35 =
    {_GEN_33[1] & _GEN_32[1], _GEN_33[0] | _GEN_34 & _GEN_32[0], _GEN_34 ^ _GEN_32[0]}
    + {_GEN_33[2] ^ _GEN_32[2], _GEN_33[1] ^ _GEN_32[1], 1'h0};
  reg        pipe_0;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_0 <= 1'h0;
    else
      pipe_0 <= |(_GEN_16[1:0]);
  end
  reg        pipe_1;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_1 <= 1'h0;
    else
      pipe_1 <= _GEN_35[2];
  end
  reg  [5:0] pipe_2;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_2 <= 6'h0;
    else
      pipe_2 <= {_GEN_30, _GEN_16[2:0], 2'h0};
  end
  reg  [5:0] pipe_3;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_3 <= 6'h0;
    else
      pipe_3 <= {4'h0, _GEN_30, _GEN_16[2]};
  end
  wire [5:0] _GEN_36 = ~pipe_1 ? pipe_2 : pipe_3;
  reg        pipe_4;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_4 <= 1'h0;
    else
      pipe_4 <= _GEN_35[1];
  end
  wire [5:0] _GEN_37 = ~pipe_4 ? _GEN_36 : {2'h0, _GEN_36[5:2]};
  reg        pipe_5;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_5 <= 1'h0;
    else
      pipe_5 <= _GEN_35[0];
  end
  wire       _GEN_38 = _GEN_37[0] & pipe_5 | (|(_GEN_36[1:0])) & pipe_4 | pipe_0 & pipe_1;
  reg  [6:0] pipe_6;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_6 <= 7'h0;
    else
      pipe_6 <= {7{_GEN_19}};
  end
  wire [6:0] _GEN_39 = {1'h0, ~pipe_5 ? _GEN_37 : {1'h0, _GEN_37[5:1]}} ^ pipe_6;
  wire [6:0] _GEN_40 = {1'h0, _GEN_29, _GEN_15[2:0], 2'h0};
  reg        pipe_7;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_7 <= 1'h0;
    else
      pipe_7 <= _GEN_19;
  end
  wire [6:0] _GEN_41 = {6'h0, pipe_7 & ~_GEN_38};
  reg        pipe_8;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_8 <= 1'h0;
    else
      pipe_8 <= _GEN_40[5];
  end
  reg        pipe_9;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_9 <= 1'h0;
    else
      pipe_9 <= _GEN_40[4];
  end
  reg        pipe_10;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_10 <= 1'h0;
    else
      pipe_10 <= _GEN_40[3];
  end
  reg        pipe_11;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_11 <= 1'h0;
    else
      pipe_11 <= _GEN_40[2];
  end
  wire [6:0] _GEN_42 =
    {_GEN_39[6], pipe_8, pipe_9, pipe_10, pipe_11, _GEN_39[1], _GEN_39[0]};
  wire [6:0] _GEN_43 =
    {1'h0, _GEN_39[5], _GEN_39[4], _GEN_39[3], _GEN_39[2], 1'h0, _GEN_41[0]};
  wire [4:0] _GEN_44 = {1'h0, _GEN_42[3:0]} + {1'h0, _GEN_43[3:0]};
  wire [3:0] _GEN_45 = {1'h0, _GEN_42[6:4]} + {1'h0, _GEN_43[6:4]};
  wire [6:0] _GEN_46 = {_GEN_45[2:0] + {2'h0, _GEN_44[4]}, _GEN_44[3:0]};
  wire       _GEN_47 = _GEN_46[6:3] == 4'h0;
  wire [2:0] _GEN_48 = _GEN_47 ? {_GEN_46[2:1], 1'h1} : _GEN_46[6:4];
  reg        pipe_12;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_12 <= 1'h0;
    else
      pipe_12 <= _GEN_48 == 3'h2;
  end
  reg  [1:0] pipe_13;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_13 <= 2'h0;
    else
      pipe_13 <= {1'h0, _GEN_48 == 3'h3};
  end
  reg        pipe_14;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_14 <= 1'h0;
    else
      pipe_14 <= _GEN_48 == 3'h1;
  end
  reg        pipe_15;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_15 <= 1'h0;
    else
      pipe_15 <= _GEN_48 == 3'h0;
  end
  wire [1:0] _GEN_49 = pipe_15 ? 2'h3 : pipe_14 ? 2'h2 : pipe_12 ? 2'h1 : pipe_13;
  reg        pipe_16;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_16 <= 1'h0;
    else
      pipe_16 <= _GEN_47;
  end
  wire [2:0] _GEN_50 = {pipe_16, _GEN_49};
  wire       _GEN_51 = _GEN_50 > 3'h5;
  reg        pipe_17;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_17 <= 1'h0;
    else
      pipe_17 <= _GEN_29;
  end
  reg        pipe_18;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_18 <= 1'h0;
    else
      pipe_18 <= pipe_17;
  end
  wire       _GEN_52 = ~(_GEN_46[6]);
  wire       _GEN_53 = ~(_GEN_46[5]);
  wire [3:0] _GEN_54 = {1'h0, pipe_16, _GEN_49};
  reg  [3:0] pipe_19;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_19 <= 4'h0;
    else
      pipe_19 <= _GEN_18;
  end
  reg  [3:0] pipe_20;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_20 <= 4'h0;
    else
      pipe_20 <= pipe_19;
  end
  wire       _GEN_55 = _GEN_54 <= pipe_20;
  reg        pipe_21;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_21 <= 1'h0;
    else
      pipe_21 <= _GEN_52;
  end
  reg        pipe_22;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_22 <= 1'h0;
    else
      pipe_22 <= _GEN_53;
  end
  reg        pipe_23;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_23 <= 1'h0;
    else
      pipe_23 <= _GEN_20;
  end
  wire       _GEN_56 = _GEN_52 & _GEN_46[5] & pipe_23;
  reg        pipe_24;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_24 <= 1'h0;
    else
      pipe_24 <= _GEN_46[6];
  end
  reg        pipe_25;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_25 <= 1'h0;
    else
      pipe_25 <= _GEN_56;
  end
  wire       _GEN_57 = {pipe_16, _GEN_49[1]} != 2'h3;
  reg  [2:0] pipe_26;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_26 <= 3'h0;
    else
      pipe_26 <= _GEN_15[5:3];
  end
  reg  [2:0] pipe_27;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_27 <= 3'h0;
    else
      pipe_27 <= pipe_26;
  end
  wire [2:0] _GEN_58 =
    pipe_24 | pipe_25 | pipe_21 & pipe_22 & pipe_18 & _GEN_55 | pipe_18 & _GEN_51
      ? _GEN_50
      : pipe_18 & _GEN_57 & _GEN_54 >= pipe_20 ? pipe_27 : 3'h1;
  reg  [5:0] pipe_28;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_28 <= 6'h0;
    else
      pipe_28 <= {_GEN_46[4:0], 1'h0};
  end
  reg  [5:0] pipe_29;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_29 <= 6'h0;
    else
      pipe_29 <= _GEN_46[5:0];
  end
  wire [5:0] _GEN_59 = _GEN_58[0] ? pipe_28 : pipe_29;
  wire [5:0] _GEN_60 = _GEN_58[1] ? {_GEN_59[3:0], 2'h0} : _GEN_59;
  wire [5:0] _GEN_61 = _GEN_58[2] ? {_GEN_60[1:0], 4'h0} : _GEN_60;
  reg        pipe_30;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_30 <= 1'h0;
    else
      pipe_30 <= _GEN_38;
  end
  reg        pipe_31;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_31 <= 1'h0;
    else
      pipe_31 <= _GEN_46[6] | _GEN_56;
  end
  reg        pipe_32;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_32 <= 1'h0;
    else
      pipe_32 <= _GEN_52 & _GEN_46[5] & pipe_17 | _GEN_52 & _GEN_53 & pipe_23;
  end
  wire [3:0] _GEN_62 =
    ~(pipe_32
        ? 4'h0
        : pipe_31
            ? 4'hF
            : pipe_21 & pipe_22 & pipe_18 & _GEN_55 & _GEN_57 ? _GEN_54 - 4'h1 : pipe_20);
  wire       _GEN_63 = ~(_GEN_62[0]);
  reg        pipe_33;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_33 <= 1'h0;
    else
      pipe_33 <= _GEN_18[0];
  end
  reg        pipe_34;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_34 <= 1'h0;
    else
      pipe_34 <= pipe_33;
  end
  reg        pipe_35;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_35 <= 1'h0;
    else
      pipe_35 <= _GEN_18[1];
  end
  reg        pipe_36;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_36 <= 1'h0;
    else
      pipe_36 <= pipe_35;
  end
  reg        pipe_37;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_37 <= 1'h0;
    else
      pipe_37 <= _GEN_18[2];
  end
  reg        pipe_38;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_38 <= 1'h0;
    else
      pipe_38 <= pipe_37;
  end
  reg        pipe_39;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_39 <= 1'h0;
    else
      pipe_39 <= _GEN_18[3];
  end
  reg        pipe_40;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_40 <= 1'h0;
    else
      pipe_40 <= pipe_39;
  end
  reg  [3:0] pipe_41;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_41 <= 4'h0;
    else
      pipe_41 <=
        {_GEN_62[2] & pipe_38,
         _GEN_62[1] & pipe_36,
         _GEN_62[0] | _GEN_63 & pipe_34,
         _GEN_63 ^ pipe_34};
  end
  reg  [3:0] pipe_42;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_42 <= 4'h0;
    else
      pipe_42 <= {_GEN_62[3] ^ pipe_40, _GEN_62[2] ^ pipe_38, _GEN_62[1] ^ pipe_36, 1'h0};
  end
  reg  [2:0] pipe_43;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_43 <= 3'h0;
    else
      pipe_43 <= _GEN_61[5:3];
  end
  wire [6:0] _GEN_64 = {pipe_41 + pipe_42, pipe_43};
  reg        pipe_44;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_44 <= 1'h0;
    else
      pipe_44 <= pipe_30 | _GEN_61[1] | _GEN_61[0];
  end
  reg        pipe_45;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_45 <= 1'h0;
    else
      pipe_45 <= _GEN_61[3];
  end
  reg        pipe_46;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_46 <= 1'h0;
    else
      pipe_46 <= _GEN_61[2];
  end
  wire [6:0] _GEN_65 = {6'h0, pipe_46 & (pipe_44 | ~pipe_44 & pipe_45)};
  wire [4:0] _GEN_66 = {1'h0, _GEN_64[3:0]} + {1'h0, _GEN_65[3:0]};
  wire [3:0] _GEN_67 = {1'h0, _GEN_64[6:4]} + {1'h0, _GEN_65[6:4]};
  wire [6:0] _GEN_68 = {_GEN_67[2:0] + {2'h0, _GEN_66[4]}, _GEN_66[3:0]};
  wire       _GEN_69 = ~_GEN_27;
  wire       _GEN_70 = ~_GEN_26;
  reg        pipe_47;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_47 <= 1'h0;
    else
      pipe_47 <= _GEN_26 & _GEN_27 & ~_GEN_19;
  end
  reg        pipe_48;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_48 <= 1'h0;
    else
      pipe_48 <= pipe_47;
  end
  reg        pipe_49;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_49 <= 1'h0;
    else
      pipe_49 <= pipe_48;
  end
  reg        pipe_50;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_50 <= 1'h0;
    else
      pipe_50 <= _GEN_70 & _GEN_27;
  end
  reg        pipe_51;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_51 <= 1'h0;
    else
      pipe_51 <= pipe_50;
  end
  reg        pipe_52;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_52 <= 1'h0;
    else
      pipe_52 <= pipe_51;
  end
  reg        pipe_53;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_53 <= 1'h0;
    else
      pipe_53 <= _GEN_26 & _GEN_69;
  end
  reg        pipe_54;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_54 <= 1'h0;
    else
      pipe_54 <= pipe_53;
  end
  reg        pipe_55;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_55 <= 1'h0;
    else
      pipe_55 <= pipe_54;
  end
  reg        pipe_56;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_56 <= 1'h0;
    else
      pipe_56 <= ~_GEN_28;
  end
  reg        pipe_57;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_57 <= 1'h0;
    else
      pipe_57 <= pipe_56;
  end
  reg        pipe_58;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_58 <= 1'h0;
    else
      pipe_58 <= pipe_57;
  end
  reg        pipe_59;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_59 <= 1'h0;
    else
      pipe_59 <= _GEN_28;
  end
  reg        pipe_60;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_60 <= 1'h0;
    else
      pipe_60 <= pipe_59;
  end
  reg        pipe_61;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_61 <= 1'h0;
    else
      pipe_61 <= pipe_60;
  end
  wire [6:0] _GEN_71 =
    pipe_58 & (pipe_49 | pipe_52 | pipe_55 | (&(_GEN_68[6:3])))
      ? 7'h78
      : pipe_61 ? 7'h7F : _GEN_68;
  reg        pipe_62;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_62 <= 1'h0;
    else
      pipe_62 <= _GEN_51;
  end
  reg        pipe_63;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_63 <= 1'h0;
    else
      pipe_63 <= _GEN_70;
  end
  reg        pipe_64;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_64 <= 1'h0;
    else
      pipe_64 <= pipe_63;
  end
  reg        pipe_65;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_65 <= 1'h0;
    else
      pipe_65 <= pipe_64;
  end
  reg        pipe_66;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_66 <= 1'h0;
    else
      pipe_66 <= _GEN_69;
  end
  reg        pipe_67;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_67 <= 1'h0;
    else
      pipe_67 <= pipe_66;
  end
  reg        pipe_68;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_68 <= 1'h0;
    else
      pipe_68 <= pipe_67;
  end
  reg        pipe_69;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_69 <= 1'h0;
    else
      pipe_69 <= ~(_GEN_20 & _GEN_24) | ~(_GEN_21 & _GEN_25) | _GEN_15[7] != _GEN_16[7];
  end
  reg        pipe_70;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_70 <= 1'h0;
    else
      pipe_70 <= pipe_69;
  end
  reg        pipe_71;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_71 <= 1'h0;
    else
      pipe_71 <= pipe_70;
  end
  reg        pipe_72;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_72 <= 1'h0;
    else
      pipe_72 <= _GEN_15[7];
  end
  reg        pipe_73;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_73 <= 1'h0;
    else
      pipe_73 <= pipe_72;
  end
  reg        pipe_74;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_74 <= 1'h0;
    else
      pipe_74 <= pipe_73;
  end
  reg  [7:0] pipe_75;
  always_ff @(posedge clk) begin
    if (reset)
      pipe_75 <= 8'h0;
    else
      pipe_75 <=
        (&(_GEN_71[6:3])) & (|(_GEN_71[2:0]))
          ? 8'h7C
          : {~((pipe_61 | pipe_62 & _GEN_68[6:3] == 4'h0 & pipe_65 & pipe_68) & pipe_71)
               & pipe_74,
             _GEN_71};
  end
  assign y = pipe_75;
endmodule
