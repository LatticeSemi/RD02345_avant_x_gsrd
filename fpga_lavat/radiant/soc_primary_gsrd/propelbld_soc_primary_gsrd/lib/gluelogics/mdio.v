
module mdio (
    input mdo_i, 
    input mdo_en_i, 
    input mdc_i, 
    output mdi_o, 
    output mdc_o, 
    inout mdio) ;
    assign mdio = (mdo_en_i ? mdo_i : 1'bz) ; 
    assign mdi_o = mdio ; 
    assign mdc_o = mdc_i ; 
endmodule



