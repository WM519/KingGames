shader_type canvas_item;
render_mode unshaded;
uniform sampler2D behind: hint_screen_texture, filter_nearest, repeat_disable;
uniform float seconds;
uniform float night;
uniform float motion;
float hash(float n){return fract(sin(n*73.281)*43758.5453);}
void fragment(){
	vec2 px = floor(UV*vec2(864.0,97.0));
	float d = px.y;
	float k = seconds*motion;
	float wind = sin(d*0.54+k*2.4)+sin(px.x*.035 + k*.9+d*.25)*.8;
	float glint = sin(floor(px.x / 12.0)*23.9 + d*25.7 + k);
	float scale = 1.0/(97.0*dFdy(UV.y));
	vec2 step_uv = SCREEN_PIXEL_SIZE*abs(scale);
	vec2 uv = SCREEN_UV + vec2(floor(wind*(1.5+d*.06)+(hash(d)-.5)*d*.17),-d*2.53-10.0+floor(wind*1.8))*step_uv;
	vec3 reflected = texture(behind,clamp(uv,vec2(.002),vec2(.998))).rgb;
	vec3 base = mix(vec3(.094,.285,.34),vec3(.046,.088,.154),night);
	vec3 col = mix(reflected*vec3(.78,.86,.97),base,.40+d*.003);
	float white = smoothstep(.92,.99,glint)*step(.7,hash(d*3.94));
	col += white*mix(vec3(.24,.32,.31),vec3(.1,.15,.2),night)*(.6+.4*sin(px.x*.1));
	if(d<2.0){col*=.7;}
	COLOR=vec4(col,1.0);
}
