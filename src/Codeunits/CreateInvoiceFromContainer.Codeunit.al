codeunit 50950 CreateInvoiceFromContainer
{
    procedure CreateInvoice(Container: record container)
    var
        PurchaseLine: record "Purchase Line";
        PurchaseHeader: record "Purchase Header";
        CreatedPurchaseHeader: record "Purchase Header";
        CreatedPurchaseLine: record "Purchase Line";
        Location: record Location;
        AssignableQty: decimal;
        AssgntAmount: Decimal;
        TotalAmount: decimal;

    begin
        AssignableQty := 0;
        AssgntAmount := 0;

        PurchaseHeader.Reset();
        // PurchaseHeader.SetFilter("Buy-from Vendor No.", Container."Vendor Code");
        PurchaseHeader.SetFilter(Container, Container.Code);
        if PurchaseHeader.findset() then
            repeat
                PurchaseHeader.CalcFields("Amount Including VAT");
                TotalAmount := PurchaseHeader."Amount Including VAT";
                PurchaseLine.Reset();
                PurchaseLine.SetFilter(PurchaseLine."Document No.", PurchaseHeader."No.");
                PurchaseLine.SetFilter("Quantity Received", '<>%1', 0);
                if PurchaseLine.FindSet() then
                    repeat
                        if Container."Item Charge Assignment" in [Container."Item Charge Assignment"::"By Volume", Container."Item Charge Assignment"::"By Weight"] then begin
                            AssignableQty := 1;
                            AssgntAmount := AssgntAmount + (PurchaseLine."Line Amount" * Container.Amount) / TotalAmount;
                        end;
                        if Container."Item Charge Assignment" = Container."Item Charge Assignment"::"By Amount" then begin
                            Location.Reset();
                            Location.SetFilter(Code, PurchaseLine."Location Code");
                            if (Location.FindFirst()) and (Location."Amount %" <> 0) then begin
                                AssignableQty := 1;
                                AssgntAmount := AssgntAmount + (Location."Amount %" * TotalAmount);
                            end;
                        end;
                    until PurchaseLine.Next() = 0;
            until PurchaseHeader.Next() = 0;

        if AssgntAmount <> 0 then begin
            CreatedPurchaseHeader.init();
            CreatedPurchaseHeader.InitInsert();
            CreatedPurchaseHeader.Validate("Document Type", CreatedPurchaseHeader."Document Type"::Invoice);
            CreatedPurchaseHeader.Validate("Buy-from Vendor No.", Container."Vendor Code");
            CreatedPurchaseHeader.validate("Posting Date", Today);
            CreatedPurchaseHeader.insert();

            CreatedPurchaseHeader.validate("Vendor Invoice No.", CreatedPurchaseHeader."No.");
            CreatedPurchaseHeader.Modify();

            CreatedPurchaseLine.init();
            CreatedPurchaseLine."Line No." := 10000;
            CreatedPurchaseLine."Document Type" := CreatedPurchaseLine."Document Type"::Invoice;
            CreatedPurchaseLine."Document No." := CreatedPurchaseHeader."No.";
            CreatedPurchaseLine.Type := CreatedPurchaseLine.Type::"Charge (Item)";
            CreatedPurchaseLine.validate("No.", 'JB-FREIGHT');
            CreatedPurchaseLine.Validate(Quantity, 1);
            CreatedPurchaseLine."Qty. to Invoice" := 1;
            CreatedPurchaseLine.Validate("Direct Unit Cost", AssgntAmount);
            CreatedPurchaseLine.Insert();
            //  SuggestAssgnt(Container, CreatedPurchaseLine, AssignableQty, AssgntAmount, AssignableQty, AssgntAmount);

            ShowItemChargeAssgnt(CreatedPurchaseLine, CreatedPurchaseHeader, Container);
            SuggestAssgnt(Container, CreatedPurchaseLine, AssignableQty, AssgntAmount, AssignableQty, AssgntAmount);
            Message('Purchase Invoice %1 is created', CreatedPurchaseHeader."No.");
        end;

    end;

    local procedure OpenPurchReceiptLines(Container: record container; PurchLine2: record "Purchase Line"; var ItemChargeAssignmentPurch: Record "Item Charge Assignment (Purch)")
    var
        PurchRcptLine: record "Purch. Rcpt. Line";
        TempPurchRcptLine: record "Purch. Rcpt. Line" temporary;
        PurchRcptHeader: record "Purch. Rcpt. Header";
        PurchReceiptLines: Page "Purch. Receipt Lines";
        DocNoFilter: text;
    begin


        PurchReceiptLines.SetTableView(PurchRcptLine);
        if ItemChargeAssignmentPurch.FindLast() then
            PurchReceiptLines.Initialize(ItemChargeAssignmentPurch, PurchLine2."Unit Cost");


        PurchRcptHeader.reset();
        PurchRcptHeader.SetFilter(Container, Container.code);
        if PurchRcptHeader.Findset() then
            repeat
                PurchRcptLine.Reset();
                PurchRcptLine.SetFilter("Document No.", PurchRcptHeader."No.");
                if PurchRcptLine.FindSet() then
                    repeat
                        TempPurchRcptLine.Copy(PurchRcptLine);
                        TempPurchRcptLine.Insert();
                    until PurchRcptLine.Next() = 0;
            until PurchRcptHeader.Next() = 0;
        if TempPurchRcptLine.FindSet() then
            repeat
                if DocNoFilter <> '' then
                    DocNoFilter += '|';
                DocNoFilter += TempPurchRcptLine."Document No.";
            until TempPurchRcptLine.Next() = 0;


        // Apply filter to normal table
        if DocNoFilter <> '' then begin
            PurchRcptLine.SetFilter("Document No.", DocNoFilter);

            AssignItemChargePurch.CreateRcptChargeAssgnt(PurchRcptLine, ItemChargeAssignmentPurch);
        end;

    end;


    procedure SuggestAssgnt(Container: record container; PurchLine: Record "Purchase Line"; TotalQtyToAssign: Decimal; TotalAmtToAssign: Decimal; TotalQtyToHandle: Decimal; TotalAmtToHandle: Decimal)
    var

        ItemChargeAssgntPurch: Record "Item Charge Assignment (Purch)";
        //AssignItemChargePurch: Codeunit "Item Charge Assgnt. (Purch.)";
        Selection: Integer;
        SelectionTxt: Text;
        SuggestItemChargeMenuTxt: Text;
    begin

        OpenPurchReceiptLines(Container, PurchLine, ItemChargeAssgntPurch);
        PurchLine.TestField("Qty. to Invoice");

        // Selection := 1;
        // if ItemChargeAssgntPurch.IsEmpty() then
        //     SuggestItemChargeMenuTxt :=
        //       StrSubstNo(ItemChargeAssignedMenu4Lbl, AssignItemChargePurch.AssignEquallyMenuText(), AssignItemChargePurch.AssignByAmountMenuText(), AssignItemChargePurch.AssignByWeightMenuText(), AssignItemChargePurch.AssignByVolumeMenuText())
        // else
        SuggestItemChargeMenuTxt :=
          StrSubstNo(ItemChargeAssignedMenu3Lbl, AssignItemChargePurch.AssignByAmountMenuText(), AssignItemChargePurch.AssignByWeightMenuText(), AssignItemChargePurch.AssignByVolumeMenuText());


        Selection := Container."Item Charge Assignment".AsInteger();

        SelectionTxt := SelectStr(Selection, SuggestItemChargeMenuTxt);

        AssignItemChargePurch.AssignItemCharges(PurchLine, TotalQtyToAssign, TotalAmtToAssign, TotalQtyToHandle, TotalAmtToHandle, SelectionTxt);
    end;




    procedure GetVATPct(PurchLine: record "Purchase Line") VATPct: Decimal
    begin
        VATPct := PurchLine."VAT %";

    end;



    local procedure CheckNoAndQuantityForItemChargeAssgnt(PurchLine: record "Purchase Line")

    begin


        PurchLine.TestField("No.");
        PurchLine.TestField(Quantity);
    end;


    procedure ShowItemChargeAssgnt(PurchLine: record "Purchase Line"; PurchHeader: record "Purchase Header"; Container: record container)
    var
        ItemChargeAssgntPurch: Record "Item Charge Assignment (Purch)";
        Currency: record currency;
        // AssignItemChargePurch: Codeunit "Item Charge Assgnt. (Purch.)";
        ItemChargeAssgnts: Page "ItemChargeAssignmentPurch";
        ItemChargeAssgntLineAmt: Decimal;

    begin
        // PurchLine.Get(PurchLine."Document Type", "Document No.", "Line No.");
        CheckNoAndQuantityForItemChargeAssgnt(PurchLine);

        if PurchHeader."Currency Code" = '' then
            Currency.InitRoundingPrecision()
        else
            Currency.Get(PurchHeader."Currency Code");
        if (PurchLine."Inv. Discount Amount" = 0) and
           (PurchLine."Line Discount Amount" = 0) and
           (not PurchHeader."Prices Including VAT")
        then
            ItemChargeAssgntLineAmt := PurchLine."Line Amount" + NonDeductibleVAT.GetNonDeductibleVATAmountForItemCost(PurchLine)
        else
            if PurchHeader."Prices Including VAT" then
                ItemChargeAssgntLineAmt :=
                  Round(PurchLine.CalcLineAmount() / (1 + GetVATPct(PurchLine) / 100), Currency."Amount Rounding Precision") + NonDeductibleVAT.GetNonDeductibleVATAmountForItemCost(PurchLine)
            else
                ItemChargeAssgntLineAmt := PurchLine.CalcLineAmount();

        ItemChargeAssgntPurch.Reset();
        ItemChargeAssgntPurch.SetRange("Document Type", PurchLine."Document Type");
        ItemChargeAssgntPurch.SetRange("Document No.", PurchLine."Document No.");
        ItemChargeAssgntPurch.SetRange("Document Line No.", PurchLine."Line No.");
        ItemChargeAssgntPurch.SetRange("Item Charge No.", PurchLine."No.");
        if not ItemChargeAssgntPurch.FindLast() then begin
            ItemChargeAssgntPurch."Document Type" := PurchLine."Document Type";
            ItemChargeAssgntPurch."Document No." := PurchLine."Document No.";
            ItemChargeAssgntPurch."Document Line No." := PurchLine."Line No.";
            ItemChargeAssgntPurch."Item Charge No." := PurchLine."No.";
            ItemChargeAssgntPurch."Unit Cost" :=
              Round(ItemChargeAssgntLineAmt / PurchLine.Quantity,
                Currency."Unit-Amount Rounding Precision");
        end;


        ItemChargeAssgntLineAmt :=
            Round(ItemChargeAssgntLineAmt * (PurchLine."Qty. to Invoice" / PurchLine.Quantity), Currency."Amount Rounding Precision");


        AssignItemChargePurch.CreateDocChargeAssgnt(ItemChargeAssgntPurch, PurchLine."Receipt No.");
        Clear(AssignItemChargePurch);
        Commit();

        ItemChargeAssgnts.Initialize(PurchLine, ItemChargeAssgntLineAmt, ItemChargeAssgntPurch);
        ItemChargeAssgnts.OpenPage();

        PurchLine.CalcFields("Qty. to Assign");
        ItemChargeAssgnts.OpenReceiptLines(Container);
        ItemChargeAssgnts.ClosePage();

    end;


    var

        NonDeductibleVAT: Codeunit "Non-Deductible VAT";
        AssignItemChargePurch: Codeunit "Item Charge Assgnt. (Purch.)";
        ItemChargeAssignedMenu4Lbl: Label '%1,%2,%3,%4', Locked = true;
        ItemChargeAssignedMenu3Lbl: Label '%1,%2,%3', Locked = true;


}