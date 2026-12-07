sampler2D Sampler0 : register(s0);
float3 gTint = float3(1.0, 1.0, 1.0);
float gBlend = 0.0;

float4 PixelShaderFunction(float2 TexCoord : TEXCOORD0, float4 Diffuse : COLOR0) : COLOR0
{
    float4 tex = tex2D(Sampler0, TexCoord);
    float3 tinted = tex.rgb * gTint;
    float3 finalRgb = lerp(tex.rgb, tinted, gBlend) * Diffuse.rgb;
    return float4(finalRgb, tex.a * Diffuse.a);
}

technique PedTon
{
    pass P0
    {
        PixelShader = compile ps_2_0 PixelShaderFunction();
    }
}
