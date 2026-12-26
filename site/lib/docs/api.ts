import api from "@/lib/generated/api.json";

export interface ApiParam {
  name: string;
  type: string;
  required: boolean;
  default?: string;
  doc: string;
}
export interface ApiCtor {
  name: string;
  doc: string;
  params: ApiParam[];
  returns?: string;
}
export interface ApiClass {
  kind: "class";
  file: string;
  doc: string;
  summary: string;
  useFor?: string;
  dontUseFor?: string;
  anatomy?: string;
  states?: string;
  tokens?: string;
  notes?: string[];
  constructors: ApiCtor[];
  statics: ApiCtor[];
}
export interface ApiEnum {
  kind: "enum";
  file: string;
  doc: string;
  values: { name: string; doc: string }[];
}

export function getApi(name: string): ApiClass | ApiEnum | undefined {
  return (api as unknown as Record<string, ApiClass | ApiEnum>)[name];
}
