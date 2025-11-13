

report 50950 "PurchAndRetExpenses"
{
    ApplicationArea = All;
    Caption = 'Purchase and Return Expenses';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = '.\.\Layouts\PurAndRetExpense.rdl';
    AllowScheduling = true;

    dataset
    {
        dataitem(Integer1; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            // Define columns
            column(Integer_Number; Integer1.Number)
            {
                IncludeCaption = false;
            }
            column(CompanyName; COMPANYNAME)
            {
                IncludeCaption = false;
            }
            column(CustFilter; InvoiceFilter)
            {
                IncludeCaption = false;
            }
            column(Title; TitleLbl)
            {
                IncludeCaption = false;
            }
            column(ShowOnlyExpenses; ShowOnlyExpenses)
            {
                IncludeCaption = false;
            }
        }
        dataitem("Purchases"; "Value Entry")
        {
            DataItemTableView = sorting("Document No.") order(ascending) where("Document Type" = filter("Purchase Invoice" | "Purchase Credit Memo"), "Entry Type" = filter(<> Rounding));
            RequestFilterFields = "Document No.", "Item Ledger Entry No.";
            column(DocNo; "Document No.")
            {
                IncludeCaption = false;
            }
            column(ValuePurchased; PurchAmount)
            {
                IncludeCaption = false;
            }
            column(PostingDate; FORMAT("Posting Date"))
            {
                IncludeCaption = false;
            }
            column(VendorNo; "Source No.")
            {
                IncludeCaption = false;
            }
            column(Type; DocumentType)
            {
                IncludeCaption = false;
            }
            column(VendorName; VendName)
            {
                IncludeCaption = false;
            }
            column(TotalInvoice; TotalPurchases)
            {
                IncludeCaption = false;
            }
            column(TotalPurchAndExp; TotalPurchAndExp)
            {
                IncludeCaption = false;
            }
            column(RecordCount2; RecordCount2)
            {
                IncludeCaption = false;
            }
            column(ItemChargeCode; "Item Charge No.")
            {
                IncludeCaption = false;
            }
            column(Amount; ExpAmount)
            {
                IncludeCaption = false;
            }
            column(ItemChargeDesc; ItemChargeDesc)
            {
                IncludeCaption = false;
            }
            column(Percentage; ExpAmount)
            {
                IncludeCaption = false;
            }
            column(LastAmount; LastAmount)
            {
                IncludeCaption = false;
            }
            column(entry; "Entry No.")
            {
                IncludeCaption = false;
            }
            column(postdate; "Posting Date")
            {
                IncludeCaption = false;
            }
            column(ShipmentCode; ShipmentCode)
            {
                IncludeCaption = false;
            }
            column(Freight; "Charges Amount")
            {
                IncludeCaption = false;
            }
            column(ItemPurchase; TotalPurchases - "Charges Amount")
            {
                IncludeCaption = false;
                AutoCalcField = true;
            }
            column(TransportCode; TransportCode)
            {
                IncludeCaption = false;
            }
            column(LastExprenseTotal; LastExprenseTotal)
            {
                IncludeCaption = false;
            }
            trigger OnPreDataItem()
            begin
                TotalPurchases := 0;
                TotalPurchAndExp := 0;
                LastExprenseTotal := 0;
            end;

            trigger OnAfterGetRecord()
            begin

                TotalPurchases := 0;
                PurchAmount := 0;
                PurchInvoiceHeader.RESET();
                PurchInvoiceHeader.SETRANGE(PurchInvoiceHeader."No.", Purchases."Document No.");

                PurchCrMemoHdr.RESET();
                PurchCrMemoHdr.SETRANGE(PurchCrMemoHdr."No.", Purchases."Document No.");
                if docno = Purchases."Document No." then
                    Purchases."Charges Amount" := 0;
                if docno <> Purchases."Document No." then
                    if PurchInvoiceHeader.FINDFIRST() then begin
                        PurchInvLine.RESET();
                        PurchInvLine.SETFILTER(PurchInvLine."Document No.", PurchInvoiceHeader."No.");
                        PurchInvLine.SETFILTER(PurchInvLine.Type, '<>%1', PurchInvLine.Type::"Charge (Item)");
                        if PurchInvLine.FINDFIRST() then begin

                            Purchases.CALCFIELDS(Purchases."Charges Amount");
                            ShipmentCode := PurchInvoiceHeader."Shipment Method Code";
                            TransportCode := PurchInvoiceHeader."Transport Method";
                            PurchInvoiceHeader.CALCFIELDS(Amount);
                            if PurchInvoiceHeader."Currency Factor" <> 0 then
                                PurchInvoiceHeader."Amount in LCY" := PurchInvoiceHeader.Amount / PurchInvoiceHeader."Currency Factor"
                            else
                                PurchInvoiceHeader."Amount in LCY" := PurchInvoiceHeader.Amount;
                            PurchAmount := PurchInvoiceHeader."Amount in LCY";
                            TotalPurchases := PurchAmount;

                            if Purchases."Document Type" = Purchases."Document Type"::"Purchase Credit Memo" then
                                DocumentType := 'Credit Memo';
                            if Purchases."Document Type" = Purchases."Document Type"::"Purchase Invoice" then
                                DocumentType := 'Invoice';
                            Vendor.RESET();
                            Vendor.SETFILTER(Vendor."No.", Purchases."Source No.");
                            if Vendor.FINDFIRST() then begin
                                VendCode := Vendor."No.";
                                VendName := Vendor.Name;
                            end;

                            if docno <> Purchases."Document No." then
                                ExpAmount := 0;
                            // IF docno=Purchases."Document No." then
                            //  TotalPurchases:=TotalPurchases+ Purchases."Cost Amount (Actual)"
                            //ELSE 
                            // TotalPurchases:=;

                            TotalPurchAndExp := TotalPurchAndExp + Purchases."Cost Amount (Actual)";
                            // END;

                            //IF  (Purchases."Item Ledger Entry No."<>ItemLedgerEntryNo)  THEN
                            // ExpAmount:=0;
                            docno := Purchases."Document No.";
                            AllValueEntry.RESET();
                            AllValueEntry.SETFILTER(AllValueEntry."Document No.", Purchases."Document No.");
                            AllValueEntry.SETFILTER("Item Charge No.", '=%1', '');
                            if AllValueEntry.FINDSET() then
                                repeat
                                    Expenses.RESET();
                                    Expenses.SETFILTER(Expenses."Item Charge No.", '<>%1', '');
                                    Expenses.SETRANGE("Item Ledger Entry No.", AllValueEntry."Item Ledger Entry No.");
                                    Expenses.SETFILTER(Expenses."Document No.", '<>%1', AllValueEntry."Document No.");
                                    //Rana task#829 18/10/22<
                                    if ItemCharge <> '' then
                                        Expenses.SETFILTER(Expenses."Item Charge No.", '=%1', ItemCharge);

                                    //Rana task#829 18/10/22>
                                    if ItemLedgerEntryNo <> AllValueEntry."Item Ledger Entry No." then
                                        if Expenses.FINDSET() then
                                            repeat
                                                ExpAmount := ExpAmount + Expenses."Cost Amount (Actual)";
                                                LastAmount := LastAmount + Expenses."Cost Amount (Actual)";
                                            until Expenses.NEXT() = 0;
                                    LastExprenseTotal := LastExprenseTotal + ExpAmount + AllValueEntry."Charges Amount";
                                    if (ShowOnlyExpenses) and (ExpAmount + AllValueEntry."Charges Amount" = 0) then begin
                                        TotalPurchases := 0;
                                        TotalPurchases := TotalPurchases - PurchAmount;
                                        PurchAmount := 0;
                                    end;
                                    ItemLedgerEntryNo := AllValueEntry."Item Ledger Entry No.";
                                until AllValueEntry.NEXT() = 0;

                        end
                        else
                            Purchases."Charges Amount" := 0;
                    end


                    else
                        if PurchCrMemoHdr.FINDFIRST() then begin
                            PurchCrMemoLine.RESET();
                            PurchCrMemoLine.SETFILTER("Document No.", PurchCrMemoHdr."No.");
                            PurchCrMemoLine.SETFILTER(Type, '<>%1', PurchCrMemoLine.Type::"Charge (Item)");
                            if PurchCrMemoLine.FINDFIRST() then begin

                                Purchases.CALCFIELDS(Purchases."Charges Amount");
                                ShipmentCode := PurchCrMemoHdr."Shipment Method Code";
                                TransportCode := PurchCrMemoHdr."Transport Method";
                                PurchCrMemoHdr.CALCFIELDS(Amount);
                                if PurchCrMemoHdr."Currency Factor" <> 0 then
                                    PurchAmount := -PurchCrMemoHdr.Amount / PurchCrMemoHdr."Currency Factor"
                                else
                                    PurchAmount := -PurchCrMemoHdr.Amount;

                                //PurchAmount:= PurchCrMemoHdr."Amount in LCY";
                                TotalPurchases := PurchAmount;

                                if Purchases."Document Type" = Purchases."Document Type"::"Purchase Credit Memo" then
                                    DocumentType := 'Credit Memo';
                                if Purchases."Document Type" = Purchases."Document Type"::"Purchase Invoice" then
                                    DocumentType := 'Invoice';
                                Vendor.RESET();
                                Vendor.SETFILTER(Vendor."No.", Purchases."Source No.");
                                if Vendor.FINDFIRST() then begin
                                    VendCode := Vendor."No.";
                                    VendName := Vendor.Name;
                                end;
                                if docno <> Purchases."Document No." then
                                    ExpAmount := 0;
                                // IF docno=Purchases."Document No." then
                                //  TotalPurchases:=TotalPurchases+ Purchases."Cost Amount (Actual)"
                                //ELSE 
                                // TotalPurchases:=;

                                TotalPurchAndExp := TotalPurchAndExp + Purchases."Cost Amount (Actual)";
                                // END;

                                //IF  (Purchases."Item Ledger Entry No."<>ItemLedgerEntryNo)  THEN
                                // ExpAmount:=0;
                                docno := Purchases."Document No.";
                                AllValueEntry.RESET();
                                AllValueEntry.SETFILTER(AllValueEntry."Document No.", Purchases."Document No.");
                                AllValueEntry.SETFILTER("Item Charge No.", '=%1', '');
                                if AllValueEntry.FINDSET() then
                                    repeat
                                        Expenses.RESET();
                                        Expenses.SETFILTER(Expenses."Item Charge No.", '<>%1', '');
                                        Expenses.SETRANGE("Item Ledger Entry No.", AllValueEntry."Item Ledger Entry No.");
                                        Expenses.SETFILTER(Expenses."Document No.", '<>%1', AllValueEntry."Document No.");
                                        if ItemLedgerEntryNo <> AllValueEntry."Item Ledger Entry No." then
                                            if Expenses.FINDSET() then
                                                repeat
                                                    ExpAmount := ExpAmount + Expenses."Cost Amount (Actual)";
                                                    LastAmount := LastAmount + Expenses."Cost Amount (Actual)";
                                                until Expenses.NEXT() = 0;

                                        LastExprenseTotal := LastExprenseTotal + ExpAmount + AllValueEntry."Charges Amount";
                                        if (ShowOnlyExpenses) and (ExpAmount + AllValueEntry."Charges Amount" = 0) then begin
                                            TotalPurchases := 0;
                                            TotalPurchases := TotalPurchases - PurchAmount;
                                            PurchAmount := 0;
                                        end;
                                        ItemLedgerEntryNo := AllValueEntry."Item Ledger Entry No.";
                                    until AllValueEntry.NEXT() = 0;

                            end
                            else
                                Purchases."Charges Amount" := 0;
                        end;



                if (PurchAmount = 0) or (TotalPurchases - "Charges Amount" = 0)
                or ((ExpAmount = 0) and (ShowOnlyExpenses))
                 then
                    CurrReport.SKIP();

            end;

        }

    }
    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(options)
                {
                    field(ShowOnlyExpensesReq; ShowOnlyExpenses)
                    {
                        ApplicationArea = All;
                        ToolTip = 'Show Only Lines with Expenses';
                        Caption = 'Show Only Lines with Expenses';

                    }
                    field(ItemChargeReq; ItemCharge)
                    {
                        ApplicationArea = All;
                        ToolTip = 'Select Charge';
                        Caption = 'Item Charge';
                        TableRelation = "Item Charge"."No.";
                    }
                }
            }
        }

    }


    trigger OnPreReport()
    begin
        TotalPurchases := 0;

        if not CurrReport.USEREQUESTPAGE then
            if Purchases.GETFILTERS <> '' then
                InvoiceFilter := Format(Purchases.GETFILTERS());
        if Expenses.GETFILTERS <> '' then
            if InvoiceFilter <> '' then
                InvoiceFilter := InvoiceFilter + ' , ' + Expenses.GETFILTERS()
            else
                InvoiceFilter := Format(Expenses.GETFILTERS());


    end;


    var
        // Record Variables        UOM: Record "Unit of Measure";
        Vendor: Record Vendor;
        Expenses: Record "Value Entry";
        PurchInvoiceHeader: Record "Purch. Inv. Header";
        AllValueEntry: Record "Value Entry";
        PurchCrMemoHdr: Record "Purch. Cr. Memo Hdr.";
        PurchCrMemoLine: Record "Purch. Cr. Memo Line";
        PurchInvLine: Record "Purch. Inv. Line";
        InvoiceFilter: Text[50];
        VendCode: Text;
        VendName: Text;
        ItemCharge: Code[10];
        ItemChargeDesc: Text;
        DocumentType: Text;
        docno: Text;
        ShipmentCode: Code[20];
        TransportCode: Code[20];
        ShowOnlyExpenses: Boolean;

        // Integer Variables
        RecordCount2: Integer;
        ItemLedgerEntryNo: Integer;
        ExpAmount: Decimal;
        LastAmount: Decimal;
        TotalPurchases: Decimal;
        TotalPurchAndExp: Decimal;
        PurchAmount: Decimal;
        LastExprenseTotal: Decimal;
        TitleLbl: Label 'Purchases & Returns Expenses';
}
