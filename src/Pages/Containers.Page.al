page 50950 Containers
{
    ApplicationArea = all;
    Caption = 'Containers';
    Editable = true;
    InsertAllowed = true;
    ModifyAllowed = true;
    DeleteAllowed = true;
    PageType = List;
    SourceTable = Container;
    UsageCategory = Lists;


    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                Caption = 'Container';
                field(code; rec.Code)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a number to identify the Container. ';
                }
                field("Vendor Code"; Rec."Vendor Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies The Related Vendor';
                }
                field("Amount"; Rec."Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Amount';
                    Editable = IsEditable;
                    Enabled = IsEditable;
                }
                field("Charge Type"; Rec."Charge Type")
                {
                    ApplicationArea = all;
                    ToolTip = 'Charge Type';
                    trigger OnValidate()
                    begin

                        if rec."Charge Type" <> rec."Charge Type"::Freight then
                            rec.Amount := 0;

                        if Rec."Charge Type" = xrec."Charge Type"::Freight then
                            rec."Item Charge Assignment" := Rec."Item Charge Assignment"::"By Weight";
                        if Rec."Charge Type" = xrec."Charge Type"::Maintenance then
                            rec."Item Charge Assignment" := Rec."Item Charge Assignment"::"By Amount";
                    end;
                }
                field("Item Charge Assignment"; Rec."Item Charge Assignment")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Item Charge Assignment';
                    trigger OnValidate()
                    begin
                        if (Rec."Charge Type" = xrec."Charge Type"::Freight) and not (rec."Item Charge Assignment" in [Rec."Item Charge Assignment"::"By Weight", Rec."Item Charge Assignment"::"By Volume"]) then
                            Error('combination of Charge Type and Item Charge Assignmemt is wrong ');
                        if (Rec."Charge Type" = xrec."Charge Type"::Maintenance) and not (rec."Item Charge Assignment" in [Rec."Item Charge Assignment"::"By Amount"]) then
                            Error('combination of Charge Type and Item Charge Assignmemt is wrong ');

                    end;


                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            group(General)
            {
                Caption = 'General';
                Image = GetEntries;

                action("Create Invoice")
                {
                    ToolTip = 'Create Invoice';
                    ApplicationArea = Suite;
                    Caption = 'Create Invoice';
                    Image = Create;

                    trigger OnAction()
                    var
                        CreateInvoiceFromContainer: Codeunit CreateInvoiceFromContainer;
                    begin
                        CreateInvoiceFromContainer.CreateInvoice(Rec);
                    end;
                }

            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IsEditable := Rec."Charge Type" = rec."Charge Type"::Freight;
    end;

    var
        IsEditable: Boolean;
}
