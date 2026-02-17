<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';


if(isset($_POST['id'])){

    $id = $_POST['id'];
    $query="SELECT authors.id, authors.author_name , authors.bio , authors.image_url , category.name FROM authors
            JOIN category ON authors.category_id = category.id
            WHERE authors.id = '$id'";
    $cmd = mysqli_query($conn,$query);      
    $json_array=array();    
    while($row=mysqli_fetch_assoc($cmd))
    {
     $json_array[]=$row;
    }
   
    $output=json_encode(['Author'=>$json_array]);    
    echo $output;
}else{
    echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}
    


?>