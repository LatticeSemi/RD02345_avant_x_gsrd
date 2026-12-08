# Selecting the protocol define in the eval_top and tb_top
f_params = open('eval/dut_params.v', 'r')
sim_val = 0
intf_type = '`define '
bit_swizz_en=0
pll_trefclk = 0.0
s_pll_trefclk = ""
dqsw=2
use_int_osc=0
eval_pll_refclk=50
eval_aclk=250
dq_bit_swizz_arr= [0x76543210,0x76543210,0x76543210,0x76543210,0x76543210,0x76543210,0x76543210,0x76543210,0x76543210]
dqsi=0
while True:
    line = f_params.readline()
    str_spl = line.split(' ')
    val = str_spl[-1]
    param = str_spl[1]
#    print('param_check: ', param)
    if param == 'SIM_VAL':
        pos = val.index(';')
        val = val[0:(pos)]
        print(param, ' = ', val)
        sim_val = int(val)
    if param == 'INTERFACE_TYPE':
        pos = val.index(';')
        val = val[1:(pos-1)]
        print(param, ' = ', val)
        intf_type = intf_type + val
    if param == 'BIT_SWIZZLE_EN':
        pos = val.index(';')
        val = val[0:(pos)]
        print(param, ' = ', val)
        bit_swizz_en = int(val)
    if param == 'REFCLK_FREQ':
        pos = val.index(';')
        val = val[0:(pos-1)]
        print(param, ' = ', val)
        pll_trefclk = 1000.0/float(val)
        s_pll_trefclk = f"{pll_trefclk:.3f}"
    if param == 'DQS_WIDTH':
        pos = val.index(';')
        val = val[0:(pos)]
        print(param, ' = ', val)
        dqsw = int(val)
    if param == 'DATA_CLK_EN':
        pos = val.index(';')
        val = val[0:(pos)]
        print(param, ' = ', val)
        dataclk_en = int(val)
    if param == 'USE_OSC_FOR_PLL_REFCLK':
        pos = val.index(';')
        val = val[0:(pos)]
        print(param, ' = ', val)
        use_int_osc = int(val)
    if param == 'EVAL_PLL_REFCLK_FREQ':
        pos = val.index(';')
        val = val[0:(pos)]
        print(param, ' = ', val)
        eval_pll_refclk = int(val)
    if param == 'EVAL_ACLK_FREQ':
        pos = val.index(';')
        val = val[0:(pos)]
        print(param, ' = ', val)
        eval_aclk = int(val)
        if (bit_swizz_en==0):
            break
    if (bit_swizz_en==1):
        dqs_swizz_str = ""
        if (dqsi < dqsw):
            dqs_swizz_str = "DQS"+str(dqsi)+"_DQBIT_SWIZZLE"
            if param == dqs_swizz_str:
                pos = val.index(';')
                val = val[0:(pos)]
                print(param, ' = ', val)
                dq_bit_swizz_arr[dqsi] = int(val)
                dqsi = dqsi + 1
        else:
            break


# Adding the protocol define in the eval_top
with open('eval/eval_top.sv', 'r') as file :
    filedata = file.read()
    filedata = filedata.replace('//SELECT_PROTOCOL', intf_type)
    file.close()

with open('eval/eval_top.sv', 'w') as file:
    file.write(filedata)
    file.close()

# Adding the protocol define in the tb_top
with open('testbench/tb_top.sv', 'r') as file :
    filedata = file.read()
    filedata = filedata.replace('//SELECT_PROTOCOL', intf_type)
    file.close()

with open('testbench/tb_top.sv', 'w') as file:
    file.write(filedata)
    file.close()

# Setting correct PLL refclk value to clock_constraint.sdc
with open('eval/clock_constraint.sdc', 'r') as file :
    filedata = file.read()
    if (use_int_osc==0):
        filedata = filedata.replace('#FOR_EXT_OSC#', "")
    if (eval_pll_refclk==50):
        filedata = filedata.replace('EVAL_PLL_REFCLK_PERIOD', "20.000")
    else:
        filedata = filedata.replace('EVAL_PLL_REFCLK_PERIOD', "8.000")
    filedata = filedata.replace('PLL_REFCLK_PERIOD', s_pll_trefclk)
    file.close()

with open('eval/clock_constraint.sdc', 'w') as file:
    file.write(filedata)
    file.close()

# UPdaing clock constraints based on Example Design options
with open('eval/constraint.pdc', 'r') as file :
    filedata = file.read()
    if (use_int_osc==1):
        filedata = filedata.replace('PCLK_FACTOR', '-multiply_by 2')
        if (eval_aclk==250):
            filedata = filedata.replace('PLL_INST_GEN_NAME', 'OSC_INT')
            filedata = filedata.replace('ACLK_FACTOR', '-multiply_by 5')
        else:
            filedata = filedata.replace('PLL_INST_GEN_NAME', 'OSC_INT')
            filedata = filedata.replace('ACLK_FACTOR', '-multiply_by 8 -divide_by 5')
    else:
        if (eval_pll_refclk==50):
            filedata = filedata.replace('PCLK_FACTOR', '-multiply_by 2')
            if (eval_aclk==250):
                filedata = filedata.replace('PLL_INST_GEN_NAME', 'OSC_EXT.REF50')
                filedata = filedata.replace('ACLK_FACTOR', '-multiply_by 5')
            else:
                filedata = filedata.replace('PLL_INST_GEN_NAME', 'OSC_EXT.REF50')
                filedata = filedata.replace('ACLK_FACTOR', '-multiply_by 8 -divide_by 5')
        else:
            filedata = filedata.replace('PCLK_FACTOR', '-multiply_by 4 -divide_by 5')
            if (eval_aclk==250):
                filedata = filedata.replace('PLL_INST_GEN_NAME', 'OSC_EXT.REF125')
                filedata = filedata.replace('ACLK_FACTOR', '-multiply_by 2')
            else:
                filedata = filedata.replace('PLL_INST_GEN_NAME', 'OSC_EXT.REF125')
                filedata = filedata.replace('ACLK_FACTOR', '-multiply_by 16 -divide_by 25')
    file.close()

with open('eval/constraint.pdc', 'w') as file:
    file.write(filedata)
    file.close()

if sim_val!=0:
    with open('eval/eval_top.sv', 'r') as file :
        filedata = file.read()
        filedata = filedata.replace('parameter SIM = 0', 'parameter SIM = 1')
        file.close()
    with open('eval/eval_top.sv', 'w') as file:
        file.write(filedata)
        file.close()


#dq_bit_swizz_arr = [591750913,1131807313,1732584193,1900041778,1985229328,1985229328,1985229328,1985229328,1985229328]
if (bit_swizz_en==1):
    dqs_grp_swizz = 0x76543210
    pos = 0
    with open('testbench/dq_bit_swizzle.vh', 'w') as file :
        file.write('  .ddr_dq_io     ({\n      ')
        for dqsi in range((dqsw-1),-1,-1):
            dqs_grp_swizz = dq_bit_swizz_arr[dqsi]
            #file.write('dqsi=%d  ' % dqsi)
            for dqi in range(7,-1,-1):
                pos = (dqs_grp_swizz >> (dqi*4)) & 0xF
                pos = pos + (dqsi * 8)
                file.write('ddr_dq_io[%d]' % pos)
                if (dqsi != (0)) or (dqi!=0):
                    file.write(', ')
            if (dqsi == (0)):
                file.write('\n  ')
            else:
                file.write('\n      ')
        file.write('}),')
    file.close()