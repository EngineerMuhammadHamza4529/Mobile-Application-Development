<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_POST['O']))
{
     $O=$_POST['O'];  
     $S=$_POST['S'];  

    $query="SELECT customers.first_name  as customer_name , customers.zip_code, 
        customers.phone,orders.total_amount ,orders.shipping_address , orders.status  FROM orders
        left join customers on orders.customer_id = customers.id 
        LIMIT $O , $S
        ";
    $cmd = mysqli_query($conn,$query);      
    $json_array=array();    
    while($row=mysqli_fetch_assoc($cmd))
    {
     $json_array[]=$row;
    }
   
    $output=json_encode(['final_order'=>$json_array]);    
    echo $output;
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>


