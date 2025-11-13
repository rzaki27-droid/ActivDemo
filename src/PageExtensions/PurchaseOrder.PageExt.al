pageextension 50950 PurchaseOrder extends "Purchase Order"
{
    layout
    {
        addafter("Assigned User ID")
        {
            field(Container; Rec.Container)
            {
                ApplicationArea = Suite;
                Importance = Additional;
                ToolTip = 'Specifies the Related Container';
                TableRelation = container.Code where("Vendor Code" = field("Buy-from Vendor No."));
            }

        }
    }
}